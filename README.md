# desarrollo-bugless

Skill de Claude Code que desarrolla una aplicación, PoC o funcionalidad a partir de una historia de usuario corta.

Analiza los huecos como lo haría QA, responde ella misma la mayoría de las preguntas y pregunta solo el stack y las reglas de negocio críticas, con "Decide tú" como opción. Después investiga, planea, desarrolla por fases y comprueba con tests, capturas en el navegador y una revisión independiente. Busca pocos bugs y una UI actual, unificada, fácil para inexpertos y rápida para expertos.

Flujo: analizar → preguntar → investigar → planear → desarrollar → comprobar y corregir.

## Instalación

```sh
git clone https://github.com/wDona/desarrollo-bugless ~/.claude/skills/desarrollo-bugless
```

## Uso

```text
/desarrollo-bugless <historia de usuario>
```

También se activa sola cuando describes algo que quieres construir.

## Ficheros que genera

El análisis queda en `docs/analisis/` del proyecto, visual y sin explicaciones:

- `diseno.md`: sistema visual y textos.
- `<modulo>.md`: roles × acciones, flujos, estados y límites de cada área.
- `historias/<AAAA-MM-DD>-<slug>.md`: historia, cambios, decisiones, pantallas, fases y comprobación.
