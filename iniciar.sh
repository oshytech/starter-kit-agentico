#!/usr/bin/env bash
set -euo pipefail

kit_dir=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
template_dir=$kit_dir/plantilla

usage() {
  printf '%s\n' 'Uso: iniciar.sh <directorio-destino> [--nombre N] [--stack node|python|go|java-gradle|generico] [--descripcion D] [--sin-git] [--dry-run]' \
    'Con solo el destino se preguntan los valores y los comandos y se pide confirmación. Con opciones no se pregunta nada.'
}

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

prompt() {
  local answer
  printf '%s [%s]: ' "$1" "$2" >&2
  IFS= read -r answer || fail 'Se ha cerrado la entrada. Usa opciones para ejecutar sin preguntas.'
  printf '%s' "${answer:-$2}"
}

is_empty() (
  shopt -s dotglob nullglob
  set -- "$1"/*
  [[ $# -eq 0 ]]
)

case "${1-}" in
  -h|--help) usage; exit 0 ;;
  -*) usage >&2; fail 'Indica primero el directorio de destino.' ;;
esac
if [[ $# -gt 0 ]]; then
  target=$1
  shift
else
  target=$(prompt 'Directorio de destino' 'mi-proyecto')
fi
[[ -n $target ]] || fail 'El destino está vacío.'
case "$target" in /*) destination=$target ;; *) destination=$PWD/$target ;; esac
while [[ $destination != / && $destination == */ ]]; do destination=${destination%/}; done

interactive=0
if [[ $# -eq 0 ]]; then interactive=1; fi
name=''
description=''
stack=generico
with_git=1
dry_run=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --nombre|--descripcion|--stack)
      [[ $# -ge 2 && -n ${2-} && ${2-} != --* ]] || fail "Falta el valor de $1."
      case "$1" in
        --nombre) name=$2 ;;
        --descripcion) description=$2 ;;
        --stack) stack=$2 ;;
      esac
      shift 2 ;;
    --sin-git) with_git=0; shift ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) fail "Opción desconocida: $1" ;;
  esac
done
[[ -d $template_dir ]] || fail 'Falta la carpeta plantilla/ junto a iniciar.sh.'

[[ ! -L $destination ]] || fail 'El destino es un enlace simbólico.'
if [[ -d $destination ]]; then
  is_empty "$destination" || fail 'El destino no está vacío (también cuentan los ficheros ocultos).'
  default_name=$(basename "$(CDPATH= cd -- "$destination" && pwd -P)")
else
  default_name=${destination##*/}
fi
# Evita copiar la plantilla dentro de sí misma, incluso a través de un enlace.
ancestor=$destination
while [[ ! -d $ancestor ]]; do
  [[ ! -e $ancestor && ! -L $ancestor ]] || fail 'Un componente del destino no es un directorio.'
  ancestor=$(dirname "$ancestor")
done
check_location() {
  local physical
  physical=$(CDPATH= cd -- "$1" && pwd -P)
  case "$physical/" in "$template_dir/"*) fail 'Elige un destino fuera de plantilla/.' ;; esac
}
check_location "$ancestor"

name=${name:-$default_name}
if [[ $interactive -eq 1 ]]; then
  name=$(prompt 'Nombre del proyecto' "$name")
  stack=$(prompt 'Stack (node, python, go, java-gradle, generico)' "$stack")
  description=$(prompt 'Descripción' "Proyecto $name.")
fi
description=${description:-Proyecto $name.}
case "$name$description" in *$'\n'*|*$'\r'*) fail 'Nombre y descripción deben ocupar una sola línea.' ;; esac
case "$stack" in node|python|go|java-gradle|generico) ;; *) fail "Stack desconocido: $stack" ;; esac
profile=$kit_dir/ajustes/$stack.conf

read_command() {
  awk -v prefix="CMD_$1=" 'index($0, prefix) == 1 {print substr($0, length(prefix) + 1); found=1; exit}
    END {if (!found) exit 1}' "$profile" || fail "Falta CMD_$1 en ajustes/$stack.conf."
}

read_section() {
  awk -v header="[$1]" '$0 == "[ci]" || $0 == "[gitignore]" {active=($0 == header); next} active {print; found=1}
    END {if (!found) exit 1}' "$profile" || fail "Falta [$1] en ajustes/$stack.conf."
}

for goal in SETUP DEV TEST LINT FMT; do
  recipe=$(read_command "$goal")
  if [[ $interactive -eq 1 ]]; then recipe=$(prompt "Receta CMD_$goal" "$recipe"); fi
  export "KIT_CMD_$goal=$recipe"
done
KIT_CI=$(read_section ci)
KIT_IGNORE=$(read_section gitignore)
export KIT_CI KIT_IGNORE
export KIT_NAME="$name" KIT_DESCRIPTION="$description"

if [[ $with_git -eq 1 ]]; then git_step='inicializar un repositorio Git vacío'; else git_step='omitir Git'; fi
if [[ $dry_run -eq 1 ]]; then
  printf 'Simulación para %s (%s) en %s\n' "$name" "$stack" "$target"
  printf 'Se copiaría plantilla/, se aplicarían ajustes/%s.conf y se ha elegido %s.\n' "$stack" "$git_step"
  printf 'Recetas que se escribirían en el Makefile:\n'
  for goal in SETUP DEV TEST LINT FMT; do
    recipe_var=KIT_CMD_$goal
    printf '  CMD_%s = %s\n' "$goal" "${!recipe_var}"
  done
  printf 'Ficheros que se crearían:\n'
  (cd "$template_dir" && find . -type f | sed 's|^\./|  |' | sort)
  printf 'No se ha escrito nada. Repite la orden sin --dry-run para crear el proyecto.\n'
  exit 0
fi

if [[ $interactive -eq 1 ]]; then
  printf '\nSe va a crear «%s» (%s) en %s y se va a %s.\n' "$name" "$stack" "$destination" "$git_step" >&2
  answer=$(prompt '¿Crear el proyecto? (s/n)' 'n')
  case "$answer" in
    s|S|si|sí|Si|Sí|SI|SÍ) ;;
    *) printf 'No se ha creado nada.\n'; exit 0 ;;
  esac
fi

if [[ $with_git -eq 1 ]]; then command -v git >/dev/null || fail 'Instala Git o usa --sin-git.'; fi
created=0
if [[ ! -d $destination ]]; then
  mkdir -p "$(dirname "$destination")"
  if mkdir "$destination"; then created=1; else fail 'No se ha podido reservar el destino.'; fi
fi
check_location "$destination"
stage=$destination/.iniciar-en-curso
mkdir "$stage" || fail 'El destino ya está en uso.'
published=()
published_count=0
cleanup() {
  local status=$? leaf
  trap - EXIT
  if [[ $status -ne 0 ]]; then
    while [[ $published_count -gt 0 ]]; do
      published_count=$((published_count - 1))
      leaf=${published[$published_count]}
      mv "$destination/$leaf" "$stage/" || { printf 'Revisa el arranque interrumpido en %s\n' "$stage" >&2; exit "$status"; }
    done
  fi
  rmdir "$stage" 2>/dev/null || rm -rf "$stage"
  if [[ $status -ne 0 && $created -eq 1 ]]; then rmdir "$destination" 2>/dev/null || :; fi
  exit "$status"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
shopt -s dotglob nullglob
for entry in "$destination"/*; do
  [[ $entry == "$stage" ]] || fail 'El destino ha recibido ficheros durante el arranque.'
done

cp -R "$template_dir/." "$stage/"
# Recorre solo el texto original. Un &, una barra o un marcador dentro del nombre son literales.
render() {
  local file=$stage/$1
  awk '
    BEGIN {
      values["<nombre-proyecto>"]=ENVIRON["KIT_NAME"]
      values["<descripcion-proyecto>"]=ENVIRON["KIT_DESCRIPTION"]
      split("setup dev test lint fmt", goals, " ")
      for (i in goals) values["<comando-" goals[i] ">"]=ENVIRON["KIT_CMD_" toupper(goals[i])]
    }
    $0 == "      # <preparacion-ci>" {print ENVIRON["KIT_CI"]; next}
    $0 == "# <entradas-gitignore>" {print ENVIRON["KIT_IGNORE"]; next}
    {
      rest=$0
      line=""
      while (match(rest, /<(nombre-proyecto|descripcion-proyecto|comando-(setup|dev|test|lint|fmt))>/)) {
        line=line substr(rest, 1, RSTART-1) values[substr(rest, RSTART, RLENGTH)]
        rest=substr(rest, RSTART+RLENGTH)
      }
      print line rest
    }' "$file" > "$stage/.render"
  mv "$stage/.render" "$file"
}
for file in AGENTS.md README.md Makefile .gitignore .github/workflows/ci.yml; do render "$file"; done
if [[ $with_git -eq 1 ]]; then
  (unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR; git init -q --template= "$stage")
fi

for entry in "$stage"/*; do
  leaf=${entry##*/}
  mv -n "$entry" "$destination/"
  [[ ! -e $entry && ! -L $entry ]] || fail "Ya existe $leaf en el destino."
  published[$published_count]=$leaf
  published_count=$((published_count + 1))
done
printf 'Proyecto creado en %s con ajustes/%s.conf. Opción de Git: %s.\n' "$target" "$stack" "$git_step"
printf 'Siguientes pasos:\n  cd %q\n  make help\n' "$target"
if [[ $stack == generico ]]; then printf '  Define las recetas CMD_ en el Makefile y completa la preparación de CI y .gitignore.\n'; fi
printf '  Completa AGENTS.md y añade los ficheros de tu stack. Después ejecuta make setup y make check.\n'
