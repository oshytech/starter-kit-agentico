# Starter Kit de desarrollo agéntico

Versión 1.0.0 · OshyTech · Gratuito, con licencia MIT

Una plantilla de repositorio ya cableada para trabajar con agentes: las reglas, los permisos, las skills, el subagente revisor, el flujo de spec a pull request y la CI encajan entre sí desde el primer commit. Tú eliges el stack y aportas el código de la aplicación.

## Uso en cinco minutos

Clona el kit (`git clone https://github.com/oshytech/starter-kit-agentico.git`) y abre una terminal en su carpeta, la que contiene `iniciar.sh`. Necesitas Bash 3.2 o posterior, las utilidades habituales de macOS o Linux y GNU Make. Git solo hace falta si dejas que el script inicialice el repositorio.

```bash
bash iniciar.sh ../etiquetas --nombre "Contador de etiquetas" --stack go --descripcion "Cuenta etiquetas distintas de la entrada estándar." --dry-run
bash iniciar.sh ../etiquetas --nombre "Contador de etiquetas" --stack go --descripcion "Cuenta etiquetas distintas de la entrada estándar."
cd ../etiquetas
make help
```

La primera orden no escribe nada: enseña las recetas y los ficheros que crearía la segunda. Después abre `AGENTS.md` y sustituye los marcadores `<...>`. Añade los ficheros de tu stack y comprueba el `Makefile` antes de preparar las dependencias.

```bash
make setup
make check
```

Para el recorrido completo, desde el directorio vacío hasta la primera pull request, sigue la [guía del primer día](GUIA-PRIMER-DIA.md).

### Opciones de arranque

```text
iniciar.sh <directorio-destino> [--nombre N] [--stack node|python|go|java-gradle|generico] [--descripcion D] [--sin-git] [--dry-run]
```

Con solo el destino, el script pregunta el nombre, el stack, la descripción y las cinco recetas, y pide confirmación antes de crear nada. Pulsa Intro para aceptar cada valor propuesto.

```bash
bash iniciar.sh ../mi-proyecto
```

Con cualquier opción no pregunta. Para lo que omitas usa el nombre del directorio, el perfil `generico` y una descripción basada en el nombre. `--sin-git` deja el proyecto como una carpeta corriente. `--dry-run` muestra lo que se haría sin escribir nada.

El destino tiene que ser una ruta nueva o una carpeta vacía; un solo fichero oculto basta para que el script se niegue. No hace ningún commit: el primero lo decides tú.

### Qué espera cada perfil

| `--stack` | Qué debes aportar al repositorio nuevo | Preparación en la CI |
| --- | --- | --- |
| `node` | `package.json` y `package-lock.json`, con los scripts `dev`, `test`, `lint` y `format` | Node.js 22 |
| `python` | `requirements-dev.txt` con pytest y Ruff, un módulo `app` ejecutable y pruebas para pytest | Python 3.12; la receta crea el entorno `.venv` |
| `go` | `go.mod` y un paquete `main` en la raíz | La versión de Go que diga `go.mod` |
| `java-gradle` | El wrapper `gradlew` y una aplicación Gradle con Checkstyle y Spotless configurados | JDK 21 (Temurin) |
| `generico` | Las cinco recetas `CMD_*` del `Makefile`, el paso de preparación de la CI y tus exclusiones de `.gitignore` | Un comentario que marca dónde insertarlo |

Cada fichero de `ajustes/` tiene las cinco recetas, el paso de YAML que prepara el entorno en la CI bajo `[ci]` y las entradas de `.gitignore` bajo `[gitignore]`. Si tu equipo usa otras herramientas, cambia ahí las recetas antes de arrancar, o edita el `Makefile` del proyecto ya creado. Las recetas son líneas de Make: escribe `$$` para un dólar que deba llegar al intérprete de comandos y `\#` para una almohadilla literal.

## Qué trae la plantilla

| Pieza | Para qué sirve |
| --- | --- |
| `AGENTS.md` | Las reglas comunes a cualquier agente: comandos, mapa, flujo de trabajo, pruebas, convenciones, límites y definición de terminado |
| `CLAUDE.md` | Importa `AGENTS.md` y añade lo propio de Claude Code: qué skill se usa en cada momento y a quién se delega la revisión |
| `.claude/settings.json` | Permisos: permite los objetivos de `make` y las consultas de Git, pregunta antes de `git push` y de instalar dependencias, y deniega la lectura de `.env`, claves y credenciales |
| `.claude/skills/` | Seis skills: `flujo-de-trabajo`, que es la propia del kit, y `tdd`, `depuracion-sistematica`, `adr`, `revision-codigo` y `commits-convencionales` |
| `.claude/agents/revisor.md` | Un subagente de solo lectura que devuelve hallazgos por gravedad, con fichero y línea, y un veredicto |
| `docs/specs/`, `docs/planes/`, `docs/decisiones/` | Las plantillas de spec, plan y ADR, y un primer ADR que explica para qué sirve el registro |
| `Makefile` | La interfaz única de comandos: `setup`, `dev`, `test`, `lint`, `fmt`, `check` y `help` |
| `.github/` | La plantilla de pull request y una CI que ejecuta `make check` |
| `.editorconfig` y `.gitignore` | El formato básico de los ficheros y las exclusiones, incluidas las de secretos |

El kit no lleva hooks. La protección se hace con los permisos de `settings.json`, que cubren la herramienta de lectura del agente. No sustituyen a mantener los secretos fuera del repositorio.

### Con Codex

`AGENTS.md` funciona igual en Codex, que lo lee desde la raíz del repositorio. Los permisos de `settings.json` y el subagente `revisor` son de Claude Code y Codex no los usa.

Codex busca las skills del repositorio en `.agents/skills/`, no en `.claude/skills/`. Para que las encuentre sin duplicarlas, enlaza cada carpeta desde la raíz del proyecto:

```bash
mkdir -p .agents/skills
for dir in .claude/skills/*/; do
  name=$(basename "$dir")
  ln -s "../../.claude/skills/$name" ".agents/skills/$name"
done
```

La skill de flujo está escrita para funcionar sin el subagente: si no existe, el agente revisa él mismo el diff criterio a criterio.

## El ejemplo y las pruebas

El [ejemplo recorrido](ejemplos/primera-funcionalidad/README.md) lleva una funcionalidad inventada de la petición a la pull request: la spec, el plan, las notas de implementación, una revisión con dos hallazgos y su corrección. Úsalo para comparar tus propios documentos.

`iniciar.sh` tiene pruebas que se ejecutan en directorios temporales y sin red. Necesitan Python 3 y, para leer YAML, PyYAML o Ruby.

```bash
bash tests/test_iniciar.sh
```

## Actualizaciones

La versión de tu copia está al principio de este fichero y en el [historial de cambios](CHANGELOG.md). Las actualizaciones se publican en este repositorio: tráelas con `git pull` y compara las piezas que hayas personalizado antes de llevarlas a tus proyectos: un repositorio ya creado no se actualiza solo.

## Licencia

MIT. El texto está en [LICENSE](LICENSE).
