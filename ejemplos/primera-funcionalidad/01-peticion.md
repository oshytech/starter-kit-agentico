# La petición original

Caso inventado. Este es el mensaje tal como llega, de quien mantiene la app que consume el servicio de notas:

> La pantalla de notas tarda en abrirse en los equipos que tienen muchas, porque `GET /notes` las devuelve todas de una vez. Necesito pedirlas por trozos, las más recientes primero, y saber cuántas hay en total para pintar «1-20 de 340».

## Lo que la petición no dice

Con ese texto se pueden construir varias funcionalidades distintas. Antes de escribir la spec, el agente hizo cinco preguntas. Cada respuesta acabó en un criterio o en el apartado de alcance.

| Pregunta | Respuesta | Dónde quedó |
| --- | --- | --- |
| ¿Cuántas notas se devuelven si el cliente no indica tamaño? | 20 | C1 |
| ¿Hay un tamaño máximo? | 100 | C2 |
| Si se pide más del máximo, ¿se recorta o se rechaza? | Se rechaza, para que el cliente no crea que ha recibido lo que pidió | C5 |
| Hoy la respuesta es una lista. ¿Puede pasar a ser un objeto con la lista y el total? | Sí. La app es el único cliente y se publica a la vez que el servicio | C3 y alcance |
| ¿Tiene que aguantar que se creen notas mientras alguien recorre las páginas? | No por ahora | Alcance |

## Cómo se pidió al agente

```text
Sigue el flujo de trabajo con esta petición. Antes de escribir la spec,
pregúntame lo que no esté claro y cambie el resultado.
```
