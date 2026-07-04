---
name: flujo-de-trabajo
description: Lleva una petición de funcionalidad de principio a fin en cinco pasos, que son spec en docs/specs, plan en docs/planes, implementación tarea a tarea con la prueba primero, revisión y pull request. Se usa cuando el usuario pide construir o cambiar un comportamiento con frases como «implementa esta funcionalidad», «sigue el flujo», «empieza por la spec», «build this feature» o «take this from spec to pull request», y para retomar una spec a medias. No se usa para preguntas sobre el código ni para erratas o cambios de formato.
---

# Flujo de trabajo: de la petición a la pull request

Cinco pasos en orden fijo: spec, plan, implementación, revisión y pull request. Cada paso deja algo escrito en el repositorio, de modo que el trabajo se puede retomar en otra sesión sin depender de la conversación.

## Cuándo usarla y cuándo no

Úsala cuando la petición cambie lo que el proyecto hace: una funcionalidad nueva, un cambio de comportamiento o un fallo cuya corrección obliga a decidir cuál es el comportamiento correcto.

No la uses para responder una pregunta sobre el código ni para explorar una idea que no se va a entregar. Para un cambio trivial, mira primero la tabla de «Cuándo saltarse pasos».

## Antes de empezar

1. Lee `AGENTS.md`. De ahí salen los comandos de prueba y de comprobación, las convenciones y los límites. Si no define cómo se ejecutan las pruebas, pregúntalo antes de seguir.
2. Mira qué hay en `docs/specs/` y `docs/planes/`. Si ya existe una spec para esta petición, retoma el primer paso sin terminar en lugar de abrir otra.

## Procedimiento

### 1. Spec

1. Calcula el número y el slug según «Cómo numerar».
2. Copia `docs/specs/000-plantilla.md` a `docs/specs/NNN-slug.md` y rellena todos sus apartados.
3. Escribe los criterios como C1, C2... Cada uno lleva una entrada y un resultado que se puedan comprobar desde fuera. Incluye al menos un caso límite o de error.
4. Pregunta al usuario lo que no esté claro y cambie el resultado. No inventes la respuesta. Lo que quede sin resolver va a «Preguntas abiertas».
5. Para y pide al usuario que apruebe la spec.

Hecho cuando: el usuario ha aprobado los criterios y ninguna pregunta abierta afecta a uno de ellos.

### 2. Plan

1. Copia `docs/planes/000-plantilla.md` a `docs/planes/NNN-slug.md`, con el mismo nombre que la spec, y enlázala.
2. Divide el trabajo en tareas T1, T2... Cada tarea dice qué criterios cubre, qué ficheros toca y qué prueba fallará antes del cambio. Una tarea cabe en un commit.
3. Ordénalas de modo que la comprobación del proyecto pase al terminar cada una.
4. Si hay que elegir entre alternativas difíciles de deshacer, registra la decisión en `docs/decisiones/` antes de implementarla. Usa la skill `adr` si existe, con la plantilla de este proyecto: pasa `--plantilla docs/decisiones/000-plantilla.md` a su script.

Hecho cuando: cada criterio aparece en al menos una tarea y cada tarea nombra su prueba.

### 3. Implementación

Para cada tarea, en orden:

1. Escribe la prueba y ejecútala con el comando de `AGENTS.md`.
2. Comprueba que falla porque el comportamiento todavía no existe, no por un import, una errata o el entorno.
3. Escribe el código mínimo que la hace pasar y ejecuta todas las pruebas.
4. Ordena el código con las pruebas en verde.
5. Marca la tarea en el plan y anota en su tabla de comprobaciones el fallo observado y el resultado final.

Usa la skill `tdd` si existe. Si una prueba falla por un motivo que no esperabas, usa `depuracion-sistematica` si existe. No empieces una tarea con pruebas en rojo de la anterior.

Hecho cuando: todas las tareas están marcadas y la comprobación completa del proyecto pasa.

### 4. Revisión

1. Reúne la ruta de la spec, la del plan, el diff completo, la lista de ficheros nuevos y la salida de la comprobación.
2. Si existe el subagente `revisor`, encárgale la revisión con ese material. Si no existe, revisa tú el diff como si fuera de otra persona: criterio a criterio y, después, todo lo que el diff toca fuera de los criterios. Usa la skill `revision-codigo` si existe: sus gravedades son las mismas, y su veredicto «Listo para integrar» equivale aquí a «Aprobado» y los otros dos, a «Requiere cambios».
3. Clasifica cada hallazgo con `fichero:línea` y una gravedad. **Bloqueante**: pérdida de datos, fallo de seguridad o el caso principal no funciona. **Importante**: un criterio incumplido, una regresión o un caso de error sin tratar. **Menor**: no cambia el comportamiento acordado.
4. Corrige los bloqueantes y los importantes. Cada corrección empieza por una prueba que reproduce el hallazgo. Si el hallazgo revela un hueco en la spec, aplica «Si la spec cambia a mitad».
5. Pide una segunda pasada sobre lo corregido y anota el veredicto en el apartado «Revisión» del plan.

Hecho cuando: el veredicto es «Aprobado» y los menores están corregidos o anotados para la pull request.

### 5. Pull request

1. Agrupa los cambios en commits que se puedan revisar por separado. Usa la skill `commits-convencionales` si existe.
2. Redacta la descripción con `.github/pull_request_template.md` si existe. Si no, incluye el resultado visible del cambio, los enlaces a la spec y al plan, una prueba por criterio, el veredicto de la revisión y lo que quede pendiente.
3. No publiques la rama ni abras la pull request sin autorización del usuario. Si no la tienes, entrega la descripción lista para pegar.

Hecho cuando: la pull request está abierta, o su descripción está entregada y el usuario sabe qué falta para publicarla.

## Cómo numerar

- La spec y su plan comparten nombre: `NNN-slug.md`. `NNN` es el mayor número usado en `docs/specs/` y `docs/planes/` más uno, con tres cifras. `000` es la plantilla y no cuenta: la primera spec es `001`.
- El slug nombra el resultado en dos a cinco palabras en minúsculas, sin tildes y con guiones: `001-paginar-listado-de-notas`.
- Un número no se reutiliza. Una spec descartada conserva el suyo y se marca como descartada en su primera línea.
- Si dos ramas eligen el mismo número, lo conserva la que se integre antes. La otra renombra su spec y su plan y corrige los enlaces.
- Las decisiones de `docs/decisiones/` llevan su propia numeración. Sigue la que indique la plantilla de esa carpeta.

## Cuándo saltarse pasos

| Tipo de cambio | Spec y plan | Prueba primero | Revisión | Pull request |
| --- | --- | --- | --- | --- |
| Funcionalidad o cambio de comportamiento | Sí | Sí | Sí | Sí |
| Fallo cuyo comportamiento correcto ya está en una spec | No. Enlaza la spec existente | Sí, la que reproduce el fallo | Sí | Sí |
| Errata, formato, comentario o renombrado interno | No | No | Lectura del diff | Sí |
| Solo documentación | No | No | Lectura del diff | Sí |

Si dudas de si un cambio es trivial, pregúntate si alguien que usa el proyecto notaría la diferencia. Si la notaría, lleva spec. Cuando saltes un paso, dilo en el resumen final y en la pull request.

## Si la spec cambia a mitad

1. Para la tarea en curso. Deja las pruebas en verde o deshaz el cambio a medias.
2. Corrige primero la spec y pide al usuario que apruebe el criterio nuevo o modificado. No adaptes la spec a lo que el código ya hace sin que nadie lo decida.
3. Revisa el plan. Desmarca las tareas hechas que dependían del criterio anterior y reescribe o añade las pendientes.
4. Cambia las pruebas antes que el código y comprueba que fallan con el criterio nuevo.
5. Si el cambio convierte el trabajo en otra funcionalidad, cierra la spec con lo construido y abre una nueva con el siguiente número.

## Formato de la salida

Al terminar cada paso, di en una línea qué has dejado escrito y qué necesitas del usuario para seguir. Al terminar el flujo, entrega este resumen:

```text
Spec: docs/specs/NNN-slug.md
Plan: docs/planes/NNN-slug.md, tareas hechas y pendientes
Comprobación: comando ejecutado y resultado
Revisión: veredicto, hallazgos corregidos y menores pendientes
Pull request: enlace, o «descripción lista, falta autorización para publicar»
Pasos saltados: ninguno, o cuáles y por qué
```

Si una prueba sigue fallando, di cuál y deja su tarea sin marcar.

## Errores frecuentes

- Escribir código antes de que el usuario apruebe la spec.
- Criterios que no se pueden probar, como «debe ser rápido». Sustitúyelos por una entrada y un resultado.
- Dar por buena una prueba que falla al importar una dependencia. Eso no demuestra que falte el comportamiento.
- Un plan con una sola tarea que lo implementa todo.
- Entregar al revisor solo `git diff`. Los ficheros nuevos sin seguimiento no aparecen ahí: añade sus rutas.
- Cambiar la spec en silencio para que coincida con el código.
