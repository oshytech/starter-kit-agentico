# Paginar el listado de notas

## Petición

Quien mantiene la app necesita pedir las notas de un equipo por páginas, las más recientes primero, y conocer el total para mostrar la posición («1-20 de 340»). Hoy `GET /notes` devuelve todas las notas del equipo en una lista.

## Comportamiento observable

| Entrada o situación | Resultado que verá el usuario |
| --- | --- |
| `GET /notes` en un equipo con 57 notas | 200. `items` con las 20 más recientes, `total` 57, `limit` 20, `offset` 0 |
| `GET /notes?limit=5&offset=10` | 200. `items` con las notas 11.ª a 15.ª, `total` 57, `limit` 5, `offset` 10 |
| `GET /notes?offset=57` | 200. `items` vacío, `total` 57 |
| `GET /notes?limit=101` | 400. `{"error": "invalid_parameter", "parameter": "limit"}` |
| `GET /notes?limit=10abc` | 400. `{"error": "invalid_parameter", "parameter": "limit"}` |
| Tres notas creadas en el mismo instante, pedidas con `limit=1` y `offset` 0, 1 y 2 | Cada petición devuelve una nota distinta, de mayor a menor `id` |

## Criterios de aceptación

- **C1.** `GET /notes` sin parámetros responde 200 con las 20 notas más recientes del equipo, ordenadas por `created_at` descendente.
- **C2.** Con `limit` (entero de 1 a 100) y `offset` (entero desde 0) responde la ventana pedida: `limit=5&offset=10` devuelve las notas 11.ª a 15.ª de ese orden.
- **C3.** El cuerpo es un objeto con `items`, `total`, `limit` y `offset`. `total` cuenta todas las notas del equipo, no las de la página.
- **C4.** Un `offset` igual o mayor que `total` responde 200 con `items` vacío.
- **C5.** Un `limit` o un `offset` que no sea un entero dentro de su rango responde 400 con `{"error": "invalid_parameter", "parameter": "limit"}` o `"offset"`, según cuál falle. Son inválidos, entre otros, `limit=0`, `limit=101`, `limit=abc`, `limit=10abc`, `limit=1.5` y `offset=-1`.
- **C6.** Las notas con el mismo `created_at` se ordenan por `id` descendente. Recorrer todas las páginas sin que se creen notas entre medias devuelve cada nota exactamente una vez.

## Alcance

- La respuesta deja de ser una lista y pasa a ser un objeto. Es un cambio incompatible, acordado con quien mantiene la app, que es el único cliente y se publica a la vez.
- Queda fuera que la paginación sea estable cuando se crean o se borran notas mientras se recorre. Si hace falta, se abrirá otra spec para paginar por cursor.
- Quedan fuera los filtros y la búsqueda.
- No cambia ningún otro endpoint.

## Preguntas abiertas

Ninguna. Las cinco dudas de la petición se resolvieron antes de aprobar la spec.

## Cambios tras la revisión

La spec se aprobó con C1 a C5. La revisión provocó dos cambios, aprobados por quien pidió la funcionalidad antes de tocar el código:

- C5 enumeraba solo valores fuera de rango. Se añadieron los ejemplos `abc`, `10abc` y `1.5`, que ya estaban cubiertos por la frase «que no sea un entero» pero no por ninguna prueba.
- C6 es nuevo. C1 no decía qué pasa cuando dos notas tienen la misma fecha.
