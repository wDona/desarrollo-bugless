---
name: desarrollo-bugless
description: Desarrolla una aplicación, PoC, pantalla o funcionalidad a partir de una historia de usuario o descripción corta (unas líneas o varios párrafos, sin clave ni título). Analiza los huecos como lo haría QA, responde ella misma la mayoría de las preguntas, pregunta al usuario solo el stack y las reglas de negocio críticas, y luego investiga, planea, desarrolla y comprueba. Úsala siempre que el usuario describa algo que quiere construir ("quiero una app que…", "hazme una PoC de…", "como usuario quiero…", "desarrolla esta historia"), aunque no diga "historia". No la uses para refinamiento QA ni Gherkin, para arreglar un bug concreto ni para cambios de pocas líneas.
---

# Desarrollo bugless

Objetivo: software con pocos bugs, fácil para usuarios inexpertos sin quitar potencia a los expertos, con una UI actual, bonita y unificada (ningún estilo ni texto que desentone). Con ritmo de PoC: el usuario responde lo mínimo, el resto lo decides tú y lo dejas escrito para que pueda cambiarlo.

Flujo: analizar → preguntar (lo mínimo) → investigar → planear → desarrollar → comprobar y corregir. No te saltes pasos, pero ajusta su profundidad al tamaño de la historia: un párrafo pide un análisis de media página, no un informe. Si la historia es grande, los pasos 1-4 se hacen una vez y los pasos 5-6 se repiten por fase (paso 4).

El análisis vive en `docs/analisis/`, visual y sin explicaciones (tablas, diagramas, casillas, símbolos). Está repartido para que dos ramas casi nunca toquen las mismas líneas:

- `diseno.md`: sistema visual y textos de todo el proyecto.
- `<modulo>.md`: roles × acciones, flujos, estados y límites de un área funcional. Proyecto pequeño: un solo `app.md`.
- `historias/<AAAA-MM-DD>-<slug>.md`: la historia, sus cambios, decisiones, pantallas, fases y comprobación. Cada historia crea el suyo.

Formato y reglas contra conflictos en [references/analisis.md](references/analisis.md). Los módulos juntos describen el proyecto entero. Estos ficheros sobreviven a la compactación del contexto y dejan al usuario ver de un vistazo lo que decidiste. En el chat, solo lo indicado al final.

## 1. Analizar

Entrada: la historia. Si trae imágenes o bocetos, léelos.

- Proyecto existente: lanza ya, en segundo plano, sus comandos de verificación (tests, typecheck, lint, build) y mide cuánto tarda cada uno. Es la línea base para detectar regresiones y decide cuántas veces se ejecuta cada comando (paso 5). Mientras corren, sigue analizando.
- Lee `diseno.md` y los módulos que toca la historia o que comparten sus entidades. Si faltan, créalos solo para esos módulos, con lo que ya hace la app (sácalo del código).
- Lo que ya existe se reutiliza y no se pregunta.

Recorre la historia con las preguntas que haría QA ([references/analisis.md](references/analisis.md), "Checklist"). Buscas huecos: lo que hay que decidir para construir y la historia no dice. Cada hueco sin decidir acaba en un bug o en un comportamiento que el usuario no quería.

- Roles × acciones: quién puede hacer qué, y qué tiene prohibido.
- Flujo principal de cada rol, y qué pasa si falla cada paso que guarda datos o llama a un servicio.
- Datos: campos, validaciones, límites (¿el valor exacto entra?), estados y transiciones prohibidas.
- Pantallas: estados vacío, cargando, error, sin permiso y éxito.
- Qué necesita el usuario inexperto para no perderse y qué hace ir rápido al experto.

Clasifica cada hueco:

- **Al usuario**, solo:
  - Stack (lenguaje, framework, base de datos, despliegue) si ni el proyecto ni la historia lo fijan.
  - Lógica de negocio crítica que la historia no resuelve: dinero, permisos y datos personales, borrado o pérdida de datos, acciones irreversibles, reglas legales, y toda regla central cuyo cambio posterior obligue a rehacer el modelo de datos.
  - Dirección visual, una sola pregunta, solo si la UI es nueva, la historia no da ninguna pista y el proyecto no tiene diseño propio. Usa `preview` con un boceto ASCII por opción.
- **Tú**, todos los demás: elige lo que haría un buen producto actual para estos usuarios y anótalo como decisión `D<n>` (tema y decisión, sin explicación). Criterio para dudas: si cambiarlo después es barato, decides tú; si es caro, es del usuario.

## 2. Preguntar

Sin preguntas para el usuario, sigue sin parar.

- Claude Code: `AskUserQuestion`, hasta 4 preguntas por llamada. Codex: `request_user_input` si está entre las herramientas. Sin herramienta: lista numerada en el chat con opciones por letra, y espera.
- 3 tandas como mucho. La segunda y la tercera, solo si las respuestas abren otra pregunta crítica. Lo que siga abierto tras la tercera, `D<n>`.
- Cada pregunta se entiende sola (nombra rol y acción), con una sola idea y un encabezado de 12 caracteres como mucho. Opciones excluyentes, cada una con una línea de qué implica. Tu recomendación va primera, con "(Recomendada)". La última opción es siempre "Decide tú". No añadas "Otro": lo pone el cliente.
- "Decide tú" = tomas la recomendada y la anotas como `D<n>` con "(delegada)". Las respuestas se anotan como `R<n>`.

## 3. Investigar

Solo lo que cambia el plan. Para en cuanto el plan no tenga dudas.

- Proyecto existente: comandos de test, lint, build y arranque (scripts, CI, Makefile); componentes, tokens de diseño y patrones que reutilizar; terminología que ya usa la UI.
- Librerías cuya API dependa de la versión: context7.
- UI nueva sin sistema de diseño: 1-3 búsquedas web de patrones actuales para este tipo de aplicación o pantalla (por ejemplo, "booking flow UX patterns 2026"). Saca decisiones concretas (disposición, componentes, interacciones), no inspiración genérica.
- Anota en "Hallazgos" lo que vas a usar, con su fuente.

## 4. Planear

1. **Sistema visual**, en `diseno.md`. El del proyecto, si existe. Si no: la librería de componentes ya instalada o, en proyecto nuevo, una consolidada del stack, y los tokens en un solo sitio (paleta con roles, escala tipográfica, espaciado, radios, sombras). Ningún color, tamaño ni espaciado fuera de los tokens: es lo que mantiene la UI unificada.
2. **Textos**, en `diseno.md`. Tono (tú o usted, uno solo), glosario (un nombre por concepto, el mismo que usa la historia), patrón de botones (verbo + objeto), patrón de errores (qué pasó + cómo seguir), formato de fechas, números y moneda.
3. **Módulos.** Edita solo las filas que cambia la historia y lístalas en "Cambios" del fichero de la historia.
4. **Pantallas**, en el fichero de la historia. Para cada una: acción principal, dónde quedan las opciones avanzadas para no estorbar al inexperto, estados y atajos para el experto. Criterios en [references/ui.md](references/ui.md).
5. **Fases y tareas**, en el fichero de la historia. Tareas en porciones verticales: cada una deja algo funcionando de punta a punta. Si salen más de 5 tareas o más de 2 pantallas nuevas, parte la historia en fases de ese tamaño como mucho. Cada fase es una historia pequeña que deja algo usable, y van en orden: flujo principal, luego alternativos, luego extras. Así cada fase cabe en el contexto con margen y se comprueba entera antes de seguir. Los criterios de aceptación ya están en los módulos (celdas, límites, fallos, estados) y en las pantallas: no se repiten en las tareas.

Nada que no salga de la historia, de una respuesta o de una decisión: más alcance es más bugs y más tiempo.

## 5. Desarrollar

Si una fase tiene 2+ tareas medianas que tocan archivos distintos y no dependen entre sí, ejecútala con la skill `multiagente` (contrato, propiedad de archivos, worktrees, oleadas). Lo demás de este paso y del 6 sigue valiendo dentro de cada bloque.

Fase a fase y, dentro de cada una, tarea a tarea:

- Primero los tests de la lógica (límites, estados, permisos, fallos), después el código, después ejecútalos. Usa el framework de tests del proyecto; en uno nuevo, el estándar del stack.
- Cada celda de la matriz es un caso (✅ positivo, ❌ negativo) y cada límite, sus dos valores. Son muchos casos: agrúpalos en tests parametrizados (uno por acción, una fila por rol), para que sean muchos casos con poco código.
- UI solo con tokens, componentes compartidos y textos del glosario. Un patrón de UI que aparece dos veces pasa a ser un componente compartido.
- Hueco nuevo durante el desarrollo: si es crítico, pregunta; si no, `D<n>` y sigue.

Cada comando de verificación se ejecuta más o menos veces según lo que tardó en la línea base. En proyecto nuevo, mídelo la primera vez que lo ejecutes. Vuelve a medir al cerrar cada fase, porque la suite crece:

- 🟢 Menos de 1 min: tras cada tarea y en cada vuelta de corrección.
- 🟡 De 1 a 10 min: tras cada tarea, solo lo relacionado con lo cambiado (el filtro del propio framework: tests de los ficheros o del módulo tocados); completo al cerrar cada fase.
- 🔴 Más de 10 min: como el 🟡, pero completo solo al cerrar la historia, en segundo plano mientras haces la revisión visual.

## 6. Comprobar y corregir

Al cerrar cada fase, repite hasta que todo pase:

1. Comandos de verificación, con su frecuencia (paso 5). Compara con la línea base: lo que pasaba y ahora falla es una regresión tuya.
2. Arranca la app y recorre los flujos y pantallas de esta fase en el navegador que haya disponible (si hay una skill para esa herramienta, cárgala antes; si no hay navegador, Playwright si está instalado). Captura cada pantalla en escritorio y en móvil y revísala con [references/ui.md](references/ui.md), "Revisión".
3. Coherencia en los ficheros cambiados: colores, tamaños y espaciados escritos fuera de los tokens, y textos fuera del glosario o con otro tono. El código antiguo que ya desentonaba no es de esta historia.
4. Revisión independiente, salvo en fases de una pantalla sin lógica: un subagente de solo lectura (`model: sonnet`, `effort: medium`, sin permiso para editar ni lanzar otros subagentes) recibe los criterios de la fase y sus ficheros, sin tu razonamiento, y busca bugs y criterios sin cubrir. Comprueba cada hallazgo antes de corregirlo.
5. Corrige y vuelve al paso 1. Si el mismo arreglo falla dos veces, para y explica qué probaste.

Marca la fase y actualiza "Comprobación" en el fichero de la historia. Si quedan fases, sigue con la siguiente sin esperar. Si el contexto se compactó, relee antes el fichero de la historia y los módulos: mandan ellos, no el resumen.

## En el chat, al terminar

- Cómo arrancarlo y la ruta del fichero de la historia.
- Las decisiones que más cambian el resultado (5 `D<n>` como mucho, una línea cada una), para que el usuario corrija las que no encajen con lo que imaginaba.
- Lo que no se pudo comprobar.

## Continuar y cambios posteriores

- "Continúa", o la skill en un proyecto con fases sin marcar: abre el fichero de historia más reciente con fases pendientes y sigue desde el paso 5 en la primera.
- Si el usuario cambia una decisión ("D3: mejor tabla que tarjetas") o una regla: actualízala en el fichero de la historia y en los módulos, ajusta el plan y el código afectados, y repite el paso 6 solo sobre lo afectado.
