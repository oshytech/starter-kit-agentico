# Revisión de 001-paginar-listado-de-notas

Informe del subagente `revisor` sobre las tareas T1 a T3, con el formato que define la plantilla, y lo que se hizo con cada hallazgo. Caso inventado.

## Primera pasada

Material recibido: la spec, el plan, el diff de `src/notes/list.js` y `src/notes/repository.js`, el fichero nuevo `test/notes/list.test.js` y la salida de `make check` sin errores.

### Criterios

| Criterio | Dónde se implementa | Prueba | Estado |
| --- | --- | --- | --- |
| C1 | `src/notes/repository.js:18` | `returns the 20 most recent notes by default` | Cumplido, con el hallazgo 2 |
| C2 | `src/notes/repository.js:19` | `returns the requested window` | Cumplido |
| C3 | `src/notes/list.js:21` | `wraps the page in an object with total, limit and offset` | Cumplido |
| C4 | `src/notes/repository.js:19` | `returns an empty page when offset is past the end` | Cumplido |
| C5 | `src/notes/list.js:12` | `rejects a limit outside 1-100`, `rejects a negative offset` | Incumplido, hallazgo 1 |

### Hallazgos

#### 1. [importante] Un `limit` que no es un número supera la validación

- Dónde: `src/notes/list.js:12`
- Qué pasa: `parseInt("abc", 10)` da `NaN`, y `NaN < 1 || NaN > 100` es falso, así que `limit=abc` pasa la comprobación de rango y la consulta falla con 500. Además `parseInt("10abc", 10)` da 10 y `parseInt("1.5", 10)` da 1: los dos se aceptan con 200.
- Qué debería pasar: C5 exige 400 para cualquier valor «que no sea un entero dentro de su rango». Lo mismo vale para `offset` en la línea 13.
- Prueba que lo distingue: pedir `limit=abc`, `limit=10abc` y `limit=1.5` y esperar 400 con `"parameter": "limit"`. Las pruebas actuales solo cubren 0, 101 y -1.

```js
const limit = parseInt(req.query.limit ?? "20", 10);
if (limit < 1 || limit > 100) return invalid(res, "limit");
```

#### 2. [importante] El orden entre notas con la misma fecha no está definido

- Dónde: `src/notes/repository.js:18`
- Qué pasa: la consulta ordena solo por `created_at`. Con dos notas creadas en el mismo instante, la base de datos puede devolverlas en un orden distinto en cada petición. Al recorrer las páginas, una nota puede salir dos veces y otra no salir.
- Qué debería pasar: la spec no lo dice. C1 habla de «las más recientes» y no define el empate. Hace falta un criterio nuevo antes de corregir el código. Un desempate por `id` descendente da un orden total.
- Prueba que lo distingue: tres notas con el mismo `created_at`, pedidas con `limit=1` y `offset` 0, 1 y 2; cada petición tiene que devolver una nota distinta y siempre en el mismo orden.

```sql
ORDER BY created_at DESC
```

### Veredicto

**Requiere cambios.** Hay dos hallazgos importantes: C5 no se cumple para valores no numéricos y la paginación puede repetir o saltarse notas. El diff no contiene cambios ajenos al plan.

## Corrección

| Hallazgo | Qué se hizo | Tarea |
| --- | --- | --- |
| 1 | Se añadieron a C5 los ejemplos `abc`, `10abc` y `1.5`. Prueba `rejects parameters that are not integers`, que falló con 500. Se sustituyó `parseInt` por una conversión que solo acepta dígitos | T4 |
| 2 | Se añadió C6 a la spec y se aprobó antes de tocar el código. Pruebas `orders notes with the same created_at by id` y `walks every page without repeating or skipping notes`. La consulta ordena por `created_at DESC, id DESC` | T5 |

El detalle de cada cambio está en las [notas de implementación](04-implementacion.md).

## Segunda pasada

Material recibido: la spec con C6, el plan con T4 y T5, el diff de las dos correcciones y la salida de `make check` sin errores.

| Criterio | Dónde se implementa | Prueba | Estado |
| --- | --- | --- | --- |
| C5 | `src/notes/list.js:4` y `src/notes/list.js:17` | `rejects parameters that are not integers` | Cumplido |
| C6 | `src/notes/repository.js:18` | `orders notes with the same created_at by id`, `walks every page without repeating or skipping notes` | Cumplido |

Sin hallazgos nuevos.

**Aprobado.** Los seis criterios tienen prueba, los dos hallazgos están corregidos con una prueba que los reproduce y `make check` pasa.
