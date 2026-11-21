# Paginar el listado de notas

Descripción de la pull request del caso inventado, escrita sobre la plantilla `.github/pull_request_template.md` del kit. El título de la pull request sería `feat: paginate note list`.

## Motivo y alcance

`GET /notes` devolvía todas las notas del equipo en una lista. Ahora devuelve una página, las más recientes primero, con el total. Por defecto son 20 notas; se piden otras ventanas con `limit` (1 a 100) y `offset`.

Cambia el contrato: la respuesta pasa de ser una lista a ser un objeto con `items`, `total`, `limit` y `offset`. Está acordado con quien mantiene la app, que es el único cliente. No cambia ningún otro endpoint.

Spec: `docs/specs/001-paginar-listado-de-notas.md`. Plan: `docs/planes/001-paginar-listado-de-notas.md`.

## Evidencia

| Criterio | Comando o entrada | Resultado observado |
| --- | --- | --- |
| C1 | `make test`, `returns the 20 most recent notes by default` | 20 notas, de más reciente a más antigua |
| C2 | `make test`, `returns the requested window` | `limit=5&offset=10` devuelve de la 11.ª a la 15.ª |
| C3 | `make test`, `wraps the page in an object with total, limit and offset` | `total` 57 con 20 `items` |
| C4 | `make test`, `returns an empty page when offset is past the end` | 200 con `items` vacío |
| C5 | `make test`, `rejects a limit outside 1-100`, `rejects a negative offset`, `rejects parameters that are not integers` | 400 con el nombre del parámetro en los seis valores probados |
| C6 | `make test`, `orders notes with the same created_at by id`, `walks every page without repeating or skipping notes` | Orden `[3, 2, 1]`; cada nota aparece una vez |
| Todos | `make check` | Lint sin avisos y 9 pruebas del listado sin fallos |

## Revisión

Primera pasada: **Requiere cambios**, con dos hallazgos importantes. Los dos están corregidos y cada uno tiene una prueba que lo reproduce:

- Un `limit` no numérico superaba la validación y acababa en 500. Corregido en `fix: reject non-integer pagination parameters`.
- El orden entre notas con la misma fecha no estaba definido. Se añadió C6 a la spec y un desempate por `id` en `fix: make note order stable for equal timestamps`.

Segunda pasada: **Aprobado**.

Límite que debe conocer quien revise: si se crean o se borran notas mientras un cliente recorre las páginas, puede ver una nota repetida o saltarse una. Está fuera del alcance de esta spec.

- [x] He comprobado el diff y los ficheros nuevos.
- [x] He incluido el resultado de `make check`.
