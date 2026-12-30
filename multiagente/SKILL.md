---
name: multiagente
description: Ejecuta trabajo de código con varios agentes que escriben en paralelo sin pisarse ni meter bugs: contrato primero, propiedad de archivos, worktrees, oleadas con un solo integrador y comprobación por resultados (sin revisión humana de código). Úsala cuando un plan (por ejemplo, de desarrollo-bugless) tenga 2 o más bloques que se puedan hacer a la vez, o cuando el usuario pida "en paralelo", "con varios agentes" o "multiagente" para escribir código. No la uses para investigar ni buscar (eso se reparte sin protocolo), ni para una cadena de pasos que dependen unos de otros.
---

# Multiagente

Objetivo: más calidad y menos tiempo de pared sin conflictos ni gasto absurdo de tokens. Paralelizar compra calidad, no velocidad gratis: cada agente extra cuesta tokens y puntos de integración.

## 0. ¿Merece la pena repartir?

Reparte solo si todo esto se cumple; si no, un solo agente:

- Hay 2+ bloques que tocan **archivos distintos** y no dependen entre sí (o solo del contrato).
- Cada bloque es de tamaño medio o más (no repartas tareas de 20 líneas: el encargo cuesta más que hacerlas).
- Código muy acoplado (un mismo módulo, archivos que se llaman en círculo) → un solo agente.

Límite: **3-4 agentes escribiendo a la vez**. Con 8 sale peor que con 4. Investigar o buscar en paralelo no tiene este límite.

## 1. Contrato antes de repartir (lo hace el orquestador, o un solo agente)

Es lo que más evita bugs: con firmas sin documentar, dos agentes acertaron 25%; con contrato completo, 89%.

1. Escribe `HANDOFF.md` en la raíz ([references/plantillas.md](references/plantillas.md)): objetivo, cuándo está terminado, decisiones, convenciones de nombres y estilo, formas de los datos (campos, tipos, list vs dict, estados).
2. Escribe el código del contrato: tipos, interfaces y **stubs que compilen**, con docstrings completos (qué recibe, qué devuelve, errores, casos límite).
3. Escribe `tasks.json`: un bloque por agente, con los archivos que posee (`mios`), de qué depende y sus tests.
4. Construye a mano lo **compartido**: `__init__`/barrels, registros de rutas, config, `package.json`, migraciones, estilos globales. Esos archivos son solo del orquestador.
5. Comprobación de cobertura: todo archivo y stub del plan tiene dueño, y ningún archivo tiene dos.

## 2. Tests que el implementador no controla

Sin revisión humana, los tests son la única defensa, y los agentes los trampean (editan, borran, casos especiales) aunque se les prohíba en el prompt.

- Un agente **distinto** del implementador escribe los tests de aceptación desde `HANDOFF.md` y el contrato, antes del código. Comprueba que **fallan** con los stubs.
- Tests de propiedades (Hypothesis, fast-check) para funciones puras: baratos y encuentran bugs reales.
- **Suite oculta** (holdout): unos cuantos tests más que guardas fuera del repo (scratchpad del orquestador). Nunca su ruta en un encargo. Se ejecuta tras integrar; si pasan los visibles y fallan los ocultos, el agente ha trampeado.
- Escribe `.multiagente/verificar.sh` (typecheck + lint + tests rápidos del bloque, sale ≠0 si algo falla) y `.multiagente/protegidos` (globs que ningún implementador toca: tests, contrato, archivos compartidos, `.multiagente/**`).

Haz commit de todo lo anterior antes de lanzar a nadie.

## 3. Preparar los worktrees

- En `.claude/settings.json` **del proyecto**: `"worktree": {"baseRef": "head"}`. Si no, los worktrees salen de la rama remota y no ven el contrato.
- `.worktreeinclude` con los `.env` y similares que hagan falta; `.claude/worktrees/` en `.gitignore`.
- Puertos, bases de datos y cachés no están aislados: si los bloques arrancan la app, dale a cada uno su puerto o su BD en el encargo.

## 4. Lanzar por oleadas

Una oleada = bloques cuyas dependencias ya están integradas. Primero los que desbloquean a otros.

- Cada bloque con el agente `multiagente-worker` (worktree propio, sonnet, hooks de guarda ya puestos). Lánzalos **en un solo mensaje**, juntos: así comparten la caché del prefijo.
- Encargo de 4 partes, **mismo prefijo** para todos y lo variable al final ([references/plantillas.md](references/plantillas.md), "Encargo"). Siempre incluye el objetivo global en una línea y la lista `mios`.
- Modelo: sonnet por defecto. Bloque delicado (concurrencia, dinero, migraciones de datos) → opus. Haiku solo si el resultado se comprueba entero con tests.
- Respuesta del worker: rama, archivos tocados, estado de `verificar.sh`, dudas. ≤150 palabras. Nada de pegar código.

## 5. Integrar (un solo integrador: tú)

Por cada rama, en orden (primero la que antes terminó):

1. `bash ~/.claude/skills/multiagente/scripts/revisar-rama.sh <rama> <base>`: falla si la rama tocó algo protegido; lista los archivos tocados para detectar solapes con otras ramas.
2. Merge a la rama de trabajo. Lockfiles: no se mezclan, se regeneran después.
3. `verificar.sh` completo + tests de aceptación de todo lo integrado. Un fallo aquí que no salía en el worktree es un error de contrato entre bloques: corrígelo en el contrato y en `HANDOFF.md`, y repite los bloques afectados.

Al cerrar la oleada: actualiza `tasks.json` (`passes`), añade al progreso de `HANDOFF.md`, commit. Luego la siguiente oleada.

## 6. Puerta final por resultados

1. Todos los tests pasan, **incluida la suite oculta**.
2. Ninguna rama editó tests ni archivos protegidos (`revisar-rama.sh`).
3. Nada de valores esperados escritos a fuego ni código que lea archivos de test (`grep` sobre el diff).
4. La app arranca desde limpio (`init.sh`/smoke) y los flujos principales funcionan (E2E o recorrido con navegador; capturas si hay UI).
5. Si los tests son de lógica crítica: mutation testing sobre lo cambiado (mutmut, Stryker). Cobertura alta con mutation score bajo = tests flojos o con exceso de mocks.
6. Un único revisor LLM al final, solo lectura y contexto limpio, buscando casos especiales para pasar tests. No revisores por cada diff.

## Si algo se tuerce

- Un worker falla dos veces en lo mismo → páralo, lee su informe y decide tú (quizá el contrato está mal).
- El contexto del orquestador se compacta → relee `HANDOFF.md` y `tasks.json`: mandan ellos, no el resumen.
- La guarda solo bloquea Edit/Write; un `cp` o `>` por Bash la salta. Es contra despistes, no contra un agente malicioso: por eso existe `revisar-rama.sh`.
