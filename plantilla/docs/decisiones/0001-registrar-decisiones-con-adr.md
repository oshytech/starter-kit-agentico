# Registrar las decisiones de arquitectura junto al código

Estado: aceptada.

## Contexto

Una pull request explica el cambio de hoy. Quien llega después y quiere cambiar un diseño necesita saber por qué se eligió y qué alternativas se descartaron, y esa conversación no suele estar donde está el código.

## Opciones consideradas

| Opción | Qué permite | Coste o límite |
| --- | --- | --- |
| Dejar el razonamiento en la conversación de la pull request | No añade ningún fichero que mantener | Hay que saber qué pull request buscar y distinguir el acuerdo final de las propuestas |
| Mantener un registro numerado en `docs/decisiones/` | El motivo se lee en el repositorio y se revisa en la misma pull request que aplica la decisión | Quien decide tiene que resumir las alternativas y enlazar los registros cuando uno sustituye a otro |

## Decisión

Se escribe un ADR por cada elección que afecte al contrato público, a las dependencias o a los límites entre módulos. Se revisa en la misma pull request que la aplica. Los detalles de implementación que se pueden deshacer sin coste van en el plan, no aquí.

## Consecuencias y revisión

Cada funcionalidad que tome una decisión de este tipo añade un fichero a esta carpeta y una línea al índice. Un registro aceptado no se edita: si la decisión cambia, se abre otro, se enlazan los dos y el anterior pasa a estado «sustituida».

Conviene revisar esta decisión si los registros dejan de consultarse o si se llenan de detalles que no condicionan ningún cambio futuro.
