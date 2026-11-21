# Notas de implementación

Lo que pasó en cada tarea del [plan](03-plan.md): la prueba que se escribió primero, el fallo que dio y el cambio que la hizo pasar. Las salidas son ilustrativas. En un proyecto real estas notas no se guardan aparte: lo que perdura va a la tabla de comprobaciones del plan y a los mensajes de commit.

## T1 · Orden y forma de la respuesta (C1, C3)

Prueba: `returns the 20 most recent notes by default`, con 57 notas de prueba.

```text
make test
  ✗ returns the 20 most recent notes by default
    expected body.items to be an array, got undefined
```

Falla por el motivo esperado: el cuerpo todavía es una lista. El cambio mínimo fue ordenar por `created_at` descendente en la consulta, limitar a 20 y devolver el objeto con `items`, `total`, `limit` y `offset`.

La segunda prueba de la tarea, `wraps the page in an object with total, limit and offset`, detectó un error del primer intento: `total` valía 20 porque se calculaba con la longitud de la página. Se corrigió con una consulta de recuento aparte.

Commit: `feat: return notes as a page object ordered by date`.

## T2 · Ventana con limit y offset (C2, C4)

Pruebas: `returns the requested window` y `returns an empty page when offset is past the end`. Las dos fallaron porque los parámetros se ignoraban. El cambio pasó `limit` y `offset` del manejador a la consulta.

Commit: `feat: support limit and offset in note list`.

## T3 · Validación de rangos (C5)

Pruebas: `rejects a limit outside 1-100`, con 0 y 101, y `rejects a negative offset`.

```text
make test
  ✗ rejects a limit outside 1-100
    expected status 400, got 200
```

El cambio añadió la comprobación de rango en el manejador y la respuesta de error con el nombre del parámetro.

Commit: `feat: reject out-of-range pagination parameters`.

En este punto `make check` pasaba y las tres tareas del plan original estaban marcadas. Se pidió la [revisión](05-revision.md).

## T4 · Valores que no son enteros (C5, hallazgo 1)

Prueba: `rejects parameters that are not integers`, con `abc`, `10abc` y `1.5`.

```text
make test
  ✗ rejects parameters that are not integers
    limit=abc: expected status 400, got 500
```

El cambio dejó de usar `parseInt` directamente. El parámetro solo se convierte si todo el texto son dígitos; cualquier otro valor se trata como inválido.

```js
function parseIntegerParam(raw, fallback) {
  if (raw === undefined) return fallback;
  return /^\d+$/.test(raw) ? Number(raw) : NaN;
}
```

La comprobación de rango pasó a escribirse en positivo, `limit >= 1 && limit <= 100`, para que `NaN` no la supere.

Commit: `fix: reject non-integer pagination parameters`.

## T5 · Desempate por id (C6, hallazgo 2)

Antes de tocar nada se corrigió la spec: se añadió C6 y quien pidió la funcionalidad lo aprobó. Después se añadió T5 al plan.

Pruebas: `orders notes with the same created_at by id` y `walks every page without repeating or skipping notes`. La primera falló con el orden `[1, 2, 3]` donde la spec pide `[3, 2, 1]`. El cambio fue una línea en la consulta:

```sql
ORDER BY created_at DESC, id DESC
```

Commit: `fix: make note order stable for equal timestamps`.

## Comprobación final

```text
make check
  lint: sin avisos
  test: 9 pruebas del listado, 0 fallos
```
