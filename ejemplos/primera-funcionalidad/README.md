# Ejemplo recorrido: paginar un listado

Una funcionalidad pequeña llevada de la petición a la pull request con el flujo del kit. Sirve para ver qué aspecto tiene cada documento cuando está terminado y qué nivel de detalle basta.

Todo el caso es inventado: el servicio de notas, quien pide el cambio, las rutas de código y las salidas de los comandos. No describe un proyecto real. El stack que se supone es el del perfil `node` del kit, pero los documentos serían iguales con cualquier otro.

## Qué hay en cada fichero

| Fichero | Paso del flujo | Dónde estaría en tu repositorio |
| --- | --- | --- |
| [01-peticion.md](01-peticion.md) | Antes del paso 1 | En la conversación con el agente o en la incidencia |
| [02-spec.md](02-spec.md) | 1. Spec | `docs/specs/001-paginar-listado-de-notas.md` |
| [03-plan.md](03-plan.md) | 2. Plan | `docs/planes/001-paginar-listado-de-notas.md` |
| [04-implementacion.md](04-implementacion.md) | 3. Implementación | En la sesión. Lo que perdura va a la tabla de comprobaciones del plan y a los commits |
| [05-revision.md](05-revision.md) | 4. Revisión | Es la salida del subagente `revisor`. El resumen va a la sección «Revisión» del plan |
| [06-pull-request.md](06-pull-request.md) | 5. Pull request | En la descripción de la pull request |

La spec y el plan se muestran en su estado final, después de la revisión. Los cambios que provocó la revisión están señalados en cada uno.

## En qué fijarse

- **La petición no basta para empezar.** Tiene cinco huecos que cambian el resultado. Se resuelven con preguntas antes de escribir la spec, no con suposiciones dentro del código.
- **Cada criterio se puede probar.** Todos llevan una entrada y un resultado. Ninguno dice «rápido» ni «correcto».
- **El plan enlaza tareas y criterios.** Cada tarea nombra el criterio que cubre y la prueba que falla antes de tocar el código.
- **Las pruebas pasaban y aun así había dos fallos.** La revisión encontró una entrada que nadie había probado y un orden que la spec no definía. Por eso la revisión es un paso y no un trámite.
- **Un hallazgo cambió la spec.** El segundo añadió un criterio. Primero se corrigió la spec, después el plan y la prueba, y al final el código.
- **La pull request no repite el diff.** Dice qué cambia para quien usa el servicio, enlaza la spec y el plan y da una prueba por criterio.
