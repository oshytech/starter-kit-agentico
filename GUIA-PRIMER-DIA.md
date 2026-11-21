# El primer día: de un directorio vacío a una funcionalidad revisada

Esta guía recorre el primer día con el kit: crear el repositorio, dejar `AGENTS.md` en condiciones, abrir la primera sesión con el agente y entregar una funcionalidad pequeña con spec, plan, pruebas, revisión y pull request.

El caso que se usa es ficticio: una utilidad de terminal que cuenta las etiquetas distintas que recibe por la entrada estándar, una por línea. Está en Go porque no necesita dependencias. Con otro stack cambian el perfil del paso 1 y el esqueleto del paso 3; el resto es igual.

Necesitas Git, GNU Make, Go y un agente instalado. Los pasos están pensados para Claude Code. Lo que cambia con Codex está en el README del kit.

## 1. Crea el repositorio

Desde la carpeta del kit, mira primero lo que va a pasar.

```bash
bash iniciar.sh ../etiquetas --stack go --nombre "Contador de etiquetas" --descripcion "Cuenta etiquetas distintas de la entrada estándar." --dry-run
```

La simulación lista las cinco recetas que irán al `Makefile` y los ficheros que se crearán, y no escribe nada. Si te convence, repite la orden sin `--dry-run`.

```bash
bash iniciar.sh ../etiquetas --stack go --nombre "Contador de etiquetas" --descripcion "Cuenta etiquetas distintas de la entrada estándar."
cd ../etiquetas
make help
```

El destino tiene que ser una ruta nueva o una carpeta vacía. El script inicializa Git y no hace ningún commit.

Antes de seguir, abre tres ficheros y léelos enteros. Son cortos y de ellos depende todo lo demás.

| Fichero | Qué mirar |
| --- | --- |
| `Makefile` | Las cinco recetas `CMD_*`. Son las órdenes que el agente ejecutará a través de `make` |
| `.claude/settings.json` | Qué órdenes se permiten, cuáles preguntan y qué lecturas se deniegan |
| `.github/workflows/ci.yml` | La CI ejecuta `make setup` y `make check`, lo mismo que tú en local |

## 2. Rellena AGENTS.md

`AGENTS.md` trae el nombre y la descripción ya escritos y varios marcadores `<...>`. Para el ejemplo:

| Marcador | Valor |
| --- | --- |
| Lo usa | Quien pasa una lista de etiquetas por una tubería de terminal |
| Stack | Go, solo con la biblioteca estándar |
| Contrato público | La salida estándar contiene un único entero y un salto de línea. Los errores van a la salida de error con código 1 |
| Ruta del código y punto de entrada | La raíz; `main.go` |
| Ruta de las pruebas | `main_test.go`, junto al código |
| Nombres | Los de `go fmt` y `go vet`; identificadores en inglés |
| Errores | Se devuelven al llamador; solo `main` decide el código de salida |

Borra el comentario del principio cuando no quede ningún marcador.

### Qué merece estar y qué no

Cada línea de este fichero se lee en todas las sesiones. Una regla merece estar si cumple dos condiciones: puedes comprobar si el agente la ha seguido y, sin ella, el agente se equivocaría.

| Merece estar | No merece estar |
| --- | --- |
| Los comandos exactos, tal como se ejecutan | El manual del lenguaje o del framework |
| Dónde está cada cosa y por dónde se empieza a leer | El árbol completo de ficheros |
| El contrato que no se puede romper | Lo que ya imponen el formateador y los analizadores |
| Lo que no se hace sin permiso | Deseos que nadie puede comprobar, como «código limpio» |
| Las convenciones que no se deducen del código | La historia de las decisiones, que va a `docs/decisiones/` |

La plantilla ocupa menos de 120 líneas. La documentación de Claude Code recomienda no pasar de 200 en un fichero de instrucciones, porque los ficheros largos se siguen peor. Si el tuyo crece, casi siempre es porque ha entrado algo de la columna derecha.

Cuando esté relleno, haz el primer commit.

```bash
git add .
git commit -m "chore: bootstrap repository from starter kit"
```

## 3. Abre la primera sesión

Abre el agente en la raíz del proyecto. Claude Code carga `CLAUDE.md`, que importa `AGENTS.md`. Antes de encargarle nada, comprueba que ha leído las reglas.

```text
Lee AGENTS.md. Dime con qué comando se ejecutan las pruebas, qué no puedes
hacer sin pedirme permiso y cuál es el primer paso si te pido una
funcionalidad nueva.
```

La respuesta tiene que nombrar `make test`, los límites del fichero y la spec en `docs/specs/`. Si falla en algo, el problema está en `AGENTS.md`: corrígelo ahora, antes de que haya código que dependa de él.

Después pídele el esqueleto. Todavía no es una funcionalidad, así que no lleva spec.

```text
Crea el esqueleto mínimo de un programa Go en la raíz: un go.mod con el
módulo example.invalid/labels y un main.go con una función main vacía.
No añadas dependencias. Después ejecuta make setup y make check.
```

Fíjate en los permisos mientras trabaja. `make check` está permitido y `make setup` pregunta, porque en un proyecto real instala dependencias. Las reglas `allow` de un repositorio solo se aplican cuando has confiado en la carpeta; las reglas `ask` y `deny` se aplican desde el principio.

`make check` tiene que terminar sin errores. Go avisará de que el paquete no tiene ficheros de prueba, y es lo esperado. Guarda el esqueleto y abre la rama de la funcionalidad.

```bash
git add go.mod main.go
git commit -m "chore: add empty Go program"
git switch -c feat/count-labels
```

## 4. Encarga la primera funcionalidad

Haz la petición como la harías a una persona, sin resolver tú los detalles.

```text
Sigue el flujo de trabajo con esta petición: quiero contar las etiquetas
distintas que llegan por la entrada estándar, una por línea. Antes de
escribir la spec, pregúntame lo que no esté claro.
```

Esa petición debería activar la skill `flujo-de-trabajo`. Si no lo hace, invócala tú escribiendo `/flujo-de-trabajo` seguido de la petición. A partir de aquí el agente trabaja y tú compruebas una cosa en cada paso.

### La spec

El agente crea `docs/specs/001-contar-etiquetas.md` y te pregunta. Con esta petición debería preguntar al menos por los espacios alrededor de una etiqueta, por las mayúsculas, por las líneas vacías y por los errores de lectura. Las respuestas acaban siendo criterios:

| Criterio | Comportamiento |
| --- | --- |
| C1 | Una etiqueta repetida, con espacios o tabuladores alrededor, cuenta una vez |
| C2 | `Azul` y `azul` cuentan por separado |
| C3 | Una entrada vacía o con solo líneas en blanco da `0` |
| C4 | Si la lectura falla, no se escribe nada en la salida estándar, se escribe un diagnóstico en la de error y el código es 1 |

Qué compruebas: que cada criterio tiene una entrada y un resultado, y que sabrías probarlo a mano. No apruebes un criterio que no sepas cómo comprobar. El agente no debe escribir código hasta que apruebes la spec.

### El plan

El agente crea `docs/planes/001-contar-etiquetas.md`, con el mismo nombre que la spec. Qué compruebas: que cada criterio aparece en alguna tarea y que cada tarea nombra la prueba con la que empieza. Aquí bastan dos tareas, una para C1 a C3 y otra para C4.

### La implementación

Qué compruebas: que la prueba se escribe y se ejecuta antes que el código, y que falla porque falta el comportamiento. Una prueba que falla por un error de compilación no demuestra nada. Si el agente escribe primero el código, páralo y pídele que empiece por la prueba.

Al terminar, la tabla de comprobaciones del plan tiene que estar rellena y `make check` tiene que pasar. Haz además una comprobación tuya, por el punto de entrada real.

```bash
printf ' azul \nazul\nAzul\n' | make dev
```

Con los criterios de arriba, la salida es `2`.

## 5. La primera revisión

El paso 4 del flujo delega la revisión en el subagente `revisor`. Trabaja en solo lectura y no ve la conversación, de modo que juzga el cambio con lo mismo que tendrá quien lea la pull request: la spec, el plan, el diff y la salida de `make check`. También puedes pedírsela tú.

```text
@agent-revisor Revisa la funcionalidad 001-contar-etiquetas. La spec y el
plan están en docs/. El diff es main.go y main_test.go, los dos nuevos.
make check pasa.
```

El informe trae una tabla de criterios, los hallazgos por gravedad con `fichero:línea` y un veredicto. Qué haces con él:

- Un hallazgo bloqueante o importante se corrige antes de la pull request, empezando por una prueba que lo reproduzca.
- Si el hallazgo descubre algo que la spec no decía, primero se corrige la spec y la apruebas tú. Después cambian el plan, la prueba y el código, en ese orden.
- Un hallazgo menor se corrige o se anota en la pull request.
- Tras corregir, se pide una segunda pasada sobre lo corregido.

Desconfía de un «Aprobado» sin tabla de criterios, y comprueba que el revisor ha recibido los ficheros nuevos: no aparecen en `git diff` hasta que se añaden.

El [ejemplo recorrido](ejemplos/primera-funcionalidad/05-revision.md) muestra una revisión completa de otra funcionalidad, con dos hallazgos, uno de los cuales obliga a cambiar la spec.

## 6. El primer ADR

La plantilla ya trae el ADR `0001`, que explica para qué sirve `docs/decisiones/`. El siguiente se escribe cuando una decisión tiene alternativas razonables y cuesta deshacerla. En el contador hay una: guardar las etiquetas en memoria o ordenarlas en un fichero temporal.

```text
Registra en un ADR la decisión de contar las etiquetas en memoria frente
a ordenarlas en disco. Incluye qué entrada obligaría a revisarla.
```

El resultado es `docs/decisiones/0002-contar-en-memoria.md` y una línea nueva en el índice de esa carpeta. Qué compruebas: que la alternativa descartada está escrita con su coste y que hay una condición concreta para reabrir la decisión.

No todas las funcionalidades llevan ADR. La mayoría no toma ninguna decisión de este tipo.

## 7. Entrega

Mira el estado, añade los ficheros y repite la comprobación.

```bash
git status --short
git add main.go main_test.go docs
make check
git commit -m "feat: count distinct labels from standard input"
```

`git push` está en la lista `ask`: el agente no publica la rama sin que lo confirmes. La descripción de la pull request sale de `.github/pull_request_template.md` y tiene que enlazar la spec y el plan y dar una prueba por criterio. Compárala con la [del ejemplo](ejemplos/primera-funcionalidad/06-pull-request.md). La funcionalidad está entregada cuando `make check` pasa también en la CI.

## 8. Ajusta las reglas cuando el agente falle

El agente fallará en algo, y las reglas del primer día no serán las del primer mes. Lo que cambia es el orden en que reaccionas:

1. Corrige el caso concreto en la sesión.
2. Espera a que se repita. Un fallo aislado no justifica una regla.
3. Cuando se repita, decide dónde va el arreglo con la tabla de abajo.
4. Escribe la regla de modo que se pueda comprobar. «Cuida los errores» no sirve. «Los diagnósticos van a la salida de error, nunca a la estándar» sí.
5. Pruébala en una sesión nueva repitiendo la petición que falló.

| Qué ha pasado | Dónde se arregla |
| --- | --- |
| Usa una orden que no es la del proyecto | La receta del `Makefile`, o el apartado de comandos de `AGENTS.md` |
| Rompe una convención que no estaba escrita | `AGENTS.md`, con un ejemplo |
| Hace algo que no debería poder hacer | `.claude/settings.json`, en `deny` o en `ask` |
| Pregunta una y otra vez por una orden inocua | `.claude/settings.json`, en `allow`, con la orden exacta |
| Se salta un paso del flujo | La skill `flujo-de-trabajo`, en la condición de «Hecho cuando» de ese paso |
| La revisión no ve algo que tú sí ves | El procedimiento de `.claude/agents/revisor.md` |

Borra también. Una regla que lleva tiempo sin evitar ningún fallo ocupa sitio y resta atención a las demás.

## Qué no hacer el primer día

- **Copiar el manual del framework en `AGENTS.md`.** El agente ya lo conoce. Escribe lo que es propio de tu proyecto.
- **Ampliar permisos para que deje de preguntar.** Permitir `Bash` entero quita las preguntas y también la protección. Añade órdenes exactas, de una en una.
- **Encargar una funcionalidad grande.** La primera debería caber en cuatro o cinco criterios. Sirve para ajustar las reglas, no para avanzar el producto.
- **Saltarte la spec porque el cambio es pequeño.** Si alguien que usa el proyecto notaría la diferencia, lleva spec.
- **Abrir un ADR por cada función.** El registro pierde valor si hay que buscar las decisiones importantes entre las triviales.
- **Añadir más skills y subagentes antes de usar los que hay.** Primero comprueba dónde falla el flujo con las piezas del kit.
