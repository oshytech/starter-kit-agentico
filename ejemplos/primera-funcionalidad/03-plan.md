# Plan de paginar el listado de notas

Spec asociada: [Paginar el listado de notas](02-spec.md).

## Tareas en orden de ejecución

- [x] **T1 · C1, C3.** Orden y forma de la respuesta en `src/notes/repository.js` y `src/notes/list.js`. Empieza con `returns the 20 most recent notes by default`, que falla porque hoy se devuelven todas las notas en una lista.
- [x] **T2 · C2, C4.** Ventana con `limit` y `offset` en `src/notes/repository.js`. Empieza con `returns the requested window`. Comprueba también que un `offset` más allá del final da `items` vacío y conserva `total`.
- [x] **T3 · C5.** Validación de rangos en `src/notes/list.js`. Empieza con `rejects a limit outside 1-100`, que falla porque `limit=0` responde 200.
- [x] **T4 · C5.** Añadida tras la revisión (hallazgo 1). Rechazar valores que no son enteros en `src/notes/list.js`. Empieza con `rejects parameters that are not integers`.
- [x] **T5 · C6.** Añadida tras la revisión (hallazgo 2). Desempate por `id` en `src/notes/repository.js`. Empieza con `orders notes with the same created_at by id`.

Todas las pruebas están en `test/notes/list.test.js`. Después de cada tarea, `make check` tiene que pasar.

## Comprobaciones

| Tarea y criterio | Comando o entrada | Fallo observado antes del cambio | Resultado después |
| --- | --- | --- | --- |
| T1 · C1, C3 | `make test`, 57 notas de prueba, `GET /notes` | El cuerpo es una lista de 57 elementos | Objeto con 20 `items`, `total` 57, `limit` 20, `offset` 0 |
| T2 · C2 | `make test`, `GET /notes?limit=5&offset=10` | 20 `items` desde la primera nota | 5 `items`, de la 11.ª a la 15.ª |
| T2 · C4 | `make test`, `GET /notes?offset=57` | 20 `items` | `items` vacío, `total` 57 |
| T3 · C5 | `make test`, `limit=0`, `limit=101`, `offset=-1` | Ninguno de los tres responde 400 | 400 con el nombre del parámetro |
| T4 · C5 | `make test`, `limit=abc`, `limit=10abc`, `limit=1.5` | 500, 200 y 200 | 400 en los tres casos |
| T5 · C6 | `make test`, tres notas con el mismo `created_at`, `limit=1` y `offset` 0, 1 y 2 | Orden `[1, 2, 3]` | Orden `[3, 2, 1]`, cada nota una vez |

## Revisión

Primera pasada sobre `src/notes/list.js`, `src/notes/repository.js` y `test/notes/list.test.js`: **Requiere cambios**, con dos hallazgos importantes. Están descritos en [05-revision.md](05-revision.md).

Los dos se corrigieron en T4 y T5. Segunda pasada sobre las líneas corregidas y sus pruebas: **Aprobado**. No quedan correcciones pendientes.
