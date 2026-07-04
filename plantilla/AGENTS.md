<!--
Qué rellenar antes de la primera sesión con el agente:
- `iniciar.sh` ya ha escrito el nombre y la descripción. Comprueba que la descripción dice qué hace el proyecto.
- Sustituye cada marcador `<...>` por un dato real. Si un apartado no aplica a tu proyecto, bórralo.
- Los comandos ya funcionan a través de `make`. Si cambias una herramienta, cambia la receta en el `Makefile`, no este fichero.
- Borra este comentario cuando no quede ningún marcador.
-->
# <nombre-proyecto>

<descripcion-proyecto>

- Lo usa: <quien-usa-el-proyecto>.
- Stack: <lenguaje-framework-y-version>.
- Contrato público: <api-formato-o-comportamiento-que-ven-los-usuarios>.

## Comandos

Ejecútalos desde la raíz y siempre a través de `make`. No llames a las herramientas que hay detrás.

```bash
make setup   # instala las dependencias; pide permiso antes de ejecutarlo
make dev     # arranca el proyecto en local
make test    # ejecuta las pruebas
make lint    # ejecuta los analizadores
make fmt     # aplica el formato
make check   # lint y test; es lo que ejecuta la CI
make help    # lista los objetivos
```

## Mapa

| Ruta | Qué hay |
| --- | --- |
| `<ruta-del-codigo>` | El código. Se empieza a leer por `<punto-de-entrada>` |
| `<ruta-de-las-pruebas>` | Las pruebas |
| `docs/specs/` | Una spec por funcionalidad: qué se construye y cómo se comprueba |
| `docs/planes/` | El plan de cada spec, con su mismo nombre de fichero |
| `docs/decisiones/` | Decisiones de arquitectura (ADR), numeradas |
| `Makefile` | Las recetas que hay detrás de cada comando |
| `.github/` | La plantilla de pull request y la CI |

## Flujo de trabajo

Toda funcionalidad y todo cambio de comportamiento siguen estos pasos, en este orden:

1. **Spec.** Copia `docs/specs/000-plantilla.md` a `docs/specs/NNN-slug.md`. `NNN` es el siguiente número libre de tres cifras. No escribas código hasta que quien pide el cambio apruebe los criterios de aceptación.
2. **Plan.** Copia `docs/planes/000-plantilla.md` con el mismo `NNN-slug`. Cada tarea cubre al menos un criterio y nombra la prueba que lo demuestra.
3. **Implementación.** Tarea a tarea. Primero la prueba, que tiene que fallar por el motivo esperado; después el código mínimo que la pasa.
4. **Revisión.** Antes de abrir la pull request se revisa el diff completo contra la spec. Los hallazgos bloqueantes e importantes se corrigen.
5. **Pull request.** Con `.github/pull_request_template.md`, enlazando la spec y el plan.

Un cambio que no altera el comportamiento (errata, formato, comentario) no necesita spec ni plan: pasa directamente a los pasos 4 y 5. Si un criterio cambia a mitad del trabajo, corrige primero la spec, después el plan y las pruebas afectadas, y por último el código.

Una decisión con alternativas y difícil de deshacer (una dependencia nueva, un formato de datos, un cambio del contrato público) se registra en `docs/decisiones/` antes de implementarla.

## Pruebas

- Están en `<ruta-de-las-pruebas>` y se ejecutan con `make test`.
- Cada criterio de la spec tiene una prueba. Se escribe antes que el código y tiene que fallar por el motivo esperado.

## Convenciones

- Mensajes de commit en formato Conventional Commits, por ejemplo `feat: add pagination to note list`.
- Cada cambio de comportamiento va en el mismo commit que su prueba.
- El formato lo decide `make fmt`. No lo ajustes a mano.
- Nombres: <convencion-de-nombres-del-proyecto>.
- Errores: <como-se-comunican-y-se-registran-los-errores>.

## Límites

- No leas ni muestres `.env`, claves ni credenciales. Si una prueba necesita un valor secreto, usa uno inventado.
- No instales ni actualices dependencias sin pedir permiso y decir para qué hacen falta.
- No ejecutes `git push` ni publiques nada sin permiso.
- No cambies el contrato público sin una spec aprobada que lo diga.
- No desactives ni borres una prueba para que pase `make check`.
- No modifiques el `Makefile`, la CI ni `.claude/settings.json` dentro de otra tarea. Proponlo como un cambio aparte.
- Usa datos inventados en pruebas y ejemplos, nunca datos reales de personas.

## Definición de terminado

Un cambio está terminado cuando se cumple todo esto:

- Cada criterio de la spec tiene una prueba, o una comprobación manual descrita paso a paso en el plan.
- `make check` termina sin errores.
- El diff solo contiene lo que pide el plan.
- La revisión no deja hallazgos bloqueantes ni importantes abiertos.
- La spec y el plan describen lo que se ha construido y todas las tareas están marcadas.
- La pull request enlaza la spec y el plan e incluye el resultado de `make check`.
