# Claude Code

@AGENTS.md

Las reglas comunes a cualquier agente están en `AGENTS.md`, que se importa arriba. Lo que sigue solo vale para Claude Code.

## Skills

Están en `.claude/skills/`. Usa cada una en su momento:

| Skill | Cuándo se usa |
| --- | --- |
| `flujo-de-trabajo` | Al recibir una petición de funcionalidad o de cambio de comportamiento. Lleva los cinco pasos del flujo, de la spec a la pull request |
| `tdd` | En cada tarea del plan, para escribir la prueba antes que el código |
| `depuracion-sistematica` | Cuando una prueba falla por un motivo distinto del esperado o aparece un error cuya causa no está clara |
| `adr` | Cuando el plan obliga a elegir entre alternativas difíciles de deshacer |
| `revision-codigo` | Cuando te pidan revisar un diff o una pull request fuera del flujo |
| `commits-convencionales` | Antes de hacer commit, para dividir los cambios y redactar los mensajes |

## Revisión

La revisión del paso 4 del flujo se delega en el subagente `revisor`, definido en `.claude/agents/revisor.md`. Trabaja en solo lectura y no ve esta conversación, así que el encargo tiene que incluir la ruta de la spec, la del plan, el diff completo con los ficheros nuevos y la salida de `make check`.

Corrige lo que marque como bloqueante o importante y vuelve a pedirle veredicto sobre lo corregido.
