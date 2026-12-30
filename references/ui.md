# UI

## Fácil para inexpertos, rápida para expertos

- Una acción principal por pantalla, la más visible. Las secundarias, con menos peso.
- Valores por defecto sensatos: el inexperto puede aceptar sin pensar.
- Opciones avanzadas detrás de una revelación progresiva ("Más opciones", panel lateral, ajustes): ocultas, nunca eliminadas.
- Atajos de teclado para las acciones frecuentes, con la tecla visible en el tooltip o en el menú. Con muchas acciones, búsqueda o paleta de comandos.
- En listas grandes: filtros, orden, búsqueda y acciones en lote.
- Deshacer en vez de confirmar en lo reversible. Confirmación solo en lo irreversible, nombrando lo que se pierde.
- Validación al salir del campo, con el mensaje junto al campo y sin borrar lo escrito.
- Estados vacíos que explican para qué es la pantalla y ofrecen la primera acción.
- Ayuda en contexto (texto bajo el campo, tooltip), no manuales.
- Lenguaje del usuario: sin códigos de error ni jerga técnica.

## Unificada y actual

- Todo valor visual sale de los tokens. La misma acción usa el mismo componente y el mismo texto en toda la app.
- Espaciado en una escala (múltiplos de 4 u 8 px) y alineado a una retícula. Espacio en blanco antes que bordes y cajas.
- Jerarquía con tamaño y peso de letra, no con más colores. Una tipografía, dos como mucho.
- Color: neutros, un primario y los semánticos (éxito, aviso, error). Contraste AA: 4,5:1 en texto normal.
- Un solo estilo de radios, sombras e iconos (una librería de iconos).
- Transiciones discretas (150-250 ms) en hover, foco y apertura; respeta `prefers-reduced-motion`.
- Skeletons para cargar contenido, no spinners a pantalla completa.
- Modo oscuro si la librería lo da casi gratis.

## Accesibilidad básica

- Foco visible y todo usable con teclado.
- Etiqueta en cada campo, texto alternativo en imágenes con significado.
- Objetivos táctiles de 44 px como mínimo.

## Revisión

Con las capturas de cada pantalla, en escritorio y en móvil:

- ¿Se entiende qué hacer en 5 segundos? ¿La acción principal es lo más visible?
- ¿Hay algo desalineado, cortado, desbordado o con un espaciado distinto al resto?
- ¿Algún color, tipografía, icono, botón o texto que no se parezca al resto de la app?
- ¿Están los estados vacío, cargando y error, y se ven bien?
- ¿Los textos siguen el tono y el glosario, sin mezclar idiomas?
- ¿Se puede usar solo con teclado y se ve el foco?
