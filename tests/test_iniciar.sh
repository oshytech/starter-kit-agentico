#!/usr/bin/env bash
set -euo pipefail

kit_dir=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
start=$kit_dir/iniciar.sh
scratch=$(mktemp -d "${TMPDIR:-/tmp}/starter-kit.XXXXXX")
count=0
current='preparación'
finish() {
  local status=$?
  rm -rf "$scratch"
  if [[ $status -ne 0 ]]; then printf 'Fallo en «%s» tras %d pruebas correctas.\n' "$current" "$count" >&2; fi
}
trap finish EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0

test_case() {
  current=$1
  shift
  "$@"
  count=$((count + 1))
  printf 'ok %d · %s\n' "$count" "$current"
}

if python3 -c 'import yaml' 2>/dev/null; then
  yaml_json() { python3 -c 'import json, sys, yaml; print(json.dumps(yaml.safe_load(sys.stdin)))'; }
elif command -v ruby >/dev/null && ruby -rpsych -rjson -e 'exit' 2>/dev/null; then
  yaml_json() { ruby -rpsych -rjson -e 'puts JSON.generate(Psych.safe_load(STDIN.read))'; }
else
  printf 'Se necesita Python 3 y, para leer YAML, PyYAML o Ruby con Psych.\n' >&2
  exit 1
fi

workflow() {
  yaml_json < "$1" | python3 -c '
import json, sys
doc = json.load(sys.stdin)
assert set(doc["on"]) == {"push", "pull_request"}
steps = doc["jobs"]["check"]["steps"]
assert steps[0]["uses"].startswith("actions/checkout@")
assert [s.get("run") for s in steps[-2:]] == ["make setup", "make check"]
stack = sys.argv[1]
actions = {"node": ("node", "node-version", "22"), "python": ("python", "python-version", "3.12"),
           "go": ("go", "go-version-file", "go.mod"), "java-gradle": ("java", "java-version", "21")}
if stack in actions:
    action, field, value = actions[stack]
    assert len(steps) == 4 and steps[1]["uses"].startswith("actions/setup-" + action + "@")
    assert steps[1]["with"][field] == value
else:
    assert len(steps) == 3
' "$2"
}

settings() {
  python3 - "$1/.claude/settings.json" <<'PY'
import json
import sys
with open(sys.argv[1], encoding="utf-8") as source:
    doc = json.load(source)
assert set(doc) == {"permissions"}
rules = doc["permissions"]
assert {"Bash(make " + t + ")" for t in ("dev", "lint", "fmt", "test", "check", "help")} <= set(rules["allow"])
assert {"Bash(make setup)", "Bash(git push *)"} <= set(rules["ask"])
assert {"Bash(git status)", "Bash(git diff *)", "Bash(git log *)"} <= set(rules["allow"])
assert "Read(./.env)" in rules["deny"] and "Bash" not in rules["allow"]
assert not any(rule.startswith(("Bash(git push", "Bash(make setup")) for rule in rules["allow"])
PY
}

help_works() {
  local output goal
  output=$(make -s -C "$1" help)
  for goal in setup dev test lint fmt check help; do
    [[ $output == *"make $goal"* ]] || return 1
  done
}

name='Un proyecto & dos'
description='Rutas a/b, \ y $ literales.'
generate() {
  bash "$start" "$1" --stack "$2" --nombre "$name" --descripcion "$description" --sin-git \
    </dev/null > "$scratch/arranque.log"
  [[ ! -e $1/.git && -f $1/.editorconfig && -f $1/.claude/agents/revisor.md ]]
}

substitutions() {
  python3 - "$1" "$kit_dir/ajustes/$2.conf" "$2" "$name" "$description" <<'PY'
import pathlib
import re
import sys
dest, profile = map(pathlib.Path, sys.argv[1:3])
stack, name, description = sys.argv[3:]
for file in ("AGENTS.md", "README.md"):
    lines = (dest / file).read_text(encoding="utf-8").splitlines()
    assert "# " + name in lines and description in lines, file
commands, sections = profile.read_text(encoding="utf-8").split("[ci]\n")
ci, ignores = sections.split("[gitignore]\n")
assert ci in (dest / ".github/workflows/ci.yml").read_text(encoding="utf-8")
assert ignores in (dest / ".gitignore").read_text(encoding="utf-8")
makefile = (dest / "Makefile").read_text(encoding="utf-8").splitlines()
for line in commands.splitlines():
    key, value = line.split("=", 1)
    assert key + " = " + value in makefile
for path in dest.rglob("*"):
    if path.is_file():
        data = path.read_bytes()
        assert b"<nombre-proyecto>" not in data and b"<descripcion-proyecto>" not in data, path
        if stack != "generico":
            assert not re.search(rb"<comando-(?:setup|dev|test|lint|fmt)>|<preparacion-ci>|<entradas-gitignore>", data), path
PY
}

test_case 'La CI de la plantilla es YAML válido' workflow "$kit_dir/plantilla/.github/workflows/ci.yml" plantilla
for stack in node python go java-gradle generico; do
  dest="$scratch/destino $stack"
  test_case "$stack · arranque sin preguntas en una ruta con espacios" generate "$dest" "$stack"
  test_case "$stack · nombre, descripción, recetas y exclusiones" substitutions "$dest" "$stack"
  test_case "$stack · make help enumera todos los objetivos" help_works "$dest"
  test_case "$stack · JSON válido y permisos de los objetivos" settings "$dest"
  test_case "$stack · CI válida con la preparación adecuada" workflow "$dest/.github/workflows/ci.yml" "$stack"
done

missing_command() {
  if make -s -C "$1" "$2" > "$scratch/make.log" 2>&1; then return 1; fi
  grep -Fq "Define $3 en el Makefile" "$scratch/make.log"
}
for pair in setup:SETUP dev:DEV test:TEST lint:LINT fmt:FMT check:LINT; do
  test_case "Genérico · ${pair%:*} señala la receta pendiente" missing_command \
    "$scratch/destino generico" "${pair%:*}" "CMD_${pair#*:}"
done

check_targets() {
  local output
  output=$(make -s -C "$scratch/destino go" check 'CMD_LINT=echo lint-ejecutado' 'CMD_TEST=echo test-ejecutado')
  [[ $output == *lint-ejecutado* && $output == *test-ejecutado* ]]
  if make -s -C "$scratch/destino go" check CMD_LINT=true CMD_TEST=false > "$scratch/make.log" 2>&1; then return 1; fi
}
test_case 'make check llama a las dos recetas y propaga un fallo' check_targets

dry_run() {
  bash "$start" "$scratch/ruta/nueva" --dry-run </dev/null > "$scratch/previa.log"
  grep -Fq 'Simulación' "$scratch/previa.log"
  grep -Fq 'CMD_TEST = <comando-test>' "$scratch/previa.log"
  grep -Fxq '  .claude/settings.json' "$scratch/previa.log"
  [[ ! -e $scratch/ruta ]]
}
test_case 'La simulación conserva incluso la ausencia del directorio padre' dry_run

dry_run_empty_dir() {
  mkdir "$scratch/vacio"
  bash "$start" "$scratch/vacio" --stack python --dry-run </dev/null > "$scratch/previa.log"
  grep -Fq 'CMD_TEST = .venv/bin/python -m pytest' "$scratch/previa.log"
  [[ -z $(ls -A "$scratch/vacio") ]]
}
test_case 'La simulación sobre un directorio vacío lo deja vacío' dry_run_empty_dir

help_after_target() {
  bash "$start" "$scratch/ayuda" --help </dev/null > "$scratch/ayuda.log"
  grep -Fq 'Uso: iniciar.sh' "$scratch/ayuda.log"
  [[ ! -e $scratch/ayuda ]]
}
test_case 'La ayuda se muestra también después del destino y no crea nada' help_after_target

refuses() {
  if bash "$start" "$@" </dev/null > "$scratch/rechazo.log" 2>&1; then return 1; fi
}
occupied() {
  mkdir "$scratch/ocupado"
  printf '%s\n' conservar > "$scratch/ocupado/.reserva"
  refuses "$scratch/ocupado" --stack node
  grep -Fq 'no está vacío' "$scratch/rechazo.log"
  [[ $(ls -A "$scratch/ocupado") == .reserva && $(cat "$scratch/ocupado/.reserva") == conservar ]]
}
test_case 'Un solo fichero oculto basta para rechazar el destino y conservarlo' occupied

empty_dir() {
  mkdir "$scratch/existente"
  (cd "$scratch/existente" && bash "$start" . --sin-git </dev/null > "$scratch/arranque.log" && make -s help > /dev/null)
  grep -Fxq '# existente' "$scratch/existente/README.md"
}
test_case 'Un directorio vacío admite el arranque desde dentro y el nombre por defecto' empty_dir

git_init() {
  bash "$start" "$scratch/anidado/proyecto" --stack node </dev/null > "$scratch/arranque.log"
  [[ -d $scratch/anidado/proyecto/.git ]]
  [[ $(git -C "$scratch/anidado/proyecto" rev-parse --is-inside-work-tree) == true ]]
  [[ $(git -C "$scratch/anidado/proyecto" rev-list --all --count) == 0 ]]
}
test_case 'Git se inicializa sin commits en un destino anidado' git_init

interactive() {
  printf '%s\n' 'Proyecto guiado' 'go' 'Descripción guiada' '' '' 'echo prueba-personalizada' '' '' 's' |
    bash "$start" "$scratch/guiado" > "$scratch/arranque.log" 2> "$scratch/preguntas.log"
  grep -Fxq '# Proyecto guiado' "$scratch/guiado/AGENTS.md"
  [[ $(make -s -C "$scratch/guiado" test) == prueba-personalizada ]]
  grep -Fxq 'CMD_LINT = go vet ./...' "$scratch/guiado/Makefile"
}
test_case 'El modo interactivo conserva los valores aceptados y aplica una receta propia' interactive

interactive_cancel() {
  printf '%s\n' 'Proyecto cancelado' 'node' '' '' '' '' '' '' 'n' |
    bash "$start" "$scratch/cancelado" > "$scratch/arranque.log" 2> "$scratch/preguntas.log"
  grep -Fq 'No se ha creado nada' "$scratch/arranque.log"
  [[ ! -e $scratch/cancelado ]]
}
test_case 'El modo interactivo no crea nada si no se confirma' interactive_cancel

no_leftovers() {
  [[ ! -e "$scratch/destino node/.iniciar-en-curso" && ! -e "$scratch/destino node/.render" ]]
  [[ $(head -n 3 "$scratch/destino node/CLAUDE.md" | grep -c '^@AGENTS.md$') == 1 ]]
  [[ $(wc -l < "$scratch/destino node/AGENTS.md") -lt 120 ]]
}
test_case 'El resultado no conserva restos del arranque y CLAUDE.md importa AGENTS.md' no_leftovers

literal_values() {
  local value='Literal <descripcion-proyecto> & $(echo ejemplo) \'
  bash "$start" "$scratch/literal" --nombre "$value" --descripcion 'Texto <comando-test>' --sin-git > "$scratch/arranque.log"
  grep -Fxq "# $value" "$scratch/literal/README.md"
  grep -Fxq 'Texto <comando-test>' "$scratch/literal/AGENTS.md"
}
test_case 'Los campos de texto no se interpretan ni se sustituyen dos veces' literal_values

test_case 'Un stack desconocido se rechaza' refuses "$scratch/invalido" --stack otro
test_case 'Una opción sin valor se rechaza' refuses "$scratch/invalido" --nombre --sin-git
test_case 'Un argumento desconocido se rechaza' refuses "$scratch/invalido" --opcion
test_case 'Los argumentos inválidos dejan el destino sin crear' test ! -e "$scratch/invalido"

failed_init() {
  mkdir "$scratch/bin" "$scratch/reintento"
  printf '%s\n' '#!/usr/bin/env bash' 'exit 1' > "$scratch/bin/git"
  chmod +x "$scratch/bin/git"
  if PATH="$scratch/bin:$PATH" bash "$start" "$scratch/reintento" --stack go > "$scratch/fallo.log" 2>&1; then return 1; fi
  [[ -z $(ls -A "$scratch/reintento") ]]
  bash "$start" "$scratch/reintento" --stack go --sin-git > "$scratch/arranque.log"
}
test_case 'Un fallo de Git deja vacío el destino y permite reintentar' failed_init

concurrent() {
  local first second successes=0
  mkdir "$scratch/compartido"
  bash "$start" "$scratch/compartido" --stack go --sin-git > "$scratch/primero.log" 2>&1 & first=$!
  bash "$start" "$scratch/compartido" --stack node --sin-git > "$scratch/segundo.log" 2>&1 & second=$!
  if wait "$first"; then successes=$((successes + 1)); fi
  if wait "$second"; then successes=$((successes + 1)); fi
  [[ $successes -eq 1 && ! -e $scratch/compartido/.iniciar-en-curso ]]
  help_works "$scratch/compartido"
}
test_case 'Dos arranques concurrentes dejan un único proyecto completo' concurrent

printf 'Resultado: %d pruebas correctas.\n' "$count"
