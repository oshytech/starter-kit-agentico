<!-- El arranque escribe el nombre y la descripción. Sustituye el ejemplo de uso por una entrada real y el resultado que esperas. -->
# <nombre-proyecto>

<descripcion-proyecto>

## Empezar

Abre una terminal en la raíz y consulta los objetivos.

```bash
make help
```

Añade los manifiestos y el punto de entrada de tu aplicación. Comprueba en el `Makefile` qué ejecuta cada objetivo. Prepara las dependencias antes de arrancar.

```bash
make setup
make dev
```

## Ejemplo de uso

`<entrada-de-ejemplo>` debe producir `<resultado-esperado>`.

## Contribuir

Acuerda el comportamiento en `docs/specs/` y divide el trabajo en `docs/planes/`. Las reglas de trabajo y la definición de terminado están en [AGENTS.md](AGENTS.md).

Antes de pedir revisión, ejecuta la misma comprobación que usa la CI.

```bash
make check
```
