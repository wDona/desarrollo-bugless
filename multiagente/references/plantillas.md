# Plantillas

## HANDOFF.md (raíz del repo, commit)

```markdown
# Objetivo
<1-2 líneas. Se copia literal en cada encargo.>

# Terminado cuando
- <criterio medible>

# Decisiones (solo se añaden)
- D1 <decisión> — por qué — AAAA-MM-DD

# Convenciones
- Nombres: <camelCase/snake_case, sufijos, idioma>
- Errores: <cómo se lanzan y propagan>
- Formas de datos: <entidad: campos y tipos; list vs dict; estados válidos>

# Fuera de alcance
- <lo que no se hace>

# Progreso
- Oleada 1: <bloques> — integrada <commit>

# Dudas abiertas
- <pregunta> — quién decide
```

## tasks.json (raíz del repo, commit)

El worker no lo toca. El orquestador solo cambia `passes` y `rama`.

```json
[
  {
    "id": "B1",
    "desc": "API de pedidos: crear y listar",
    "mios": ["src/pedidos/**", "src/pedidos.test.ts"],
    "depende": [],
    "oleada": 1,
    "tests": "npm test -- src/pedidos",
    "modelo": "sonnet",
    "rama": null,
    "passes": false
  }
]
```

`mios` no puede contener nada de `.multiagente/protegidos`. Si el worker escribe sus propios tests unitarios, van dentro de `mios`; los de aceptación son protegidos.

## .multiagente/protegidos (commit)

```
tests/aceptacion/**
src/contrato/**
src/index.ts
package.json
*.lock
.multiagente/**
HANDOFF.md
tasks.json
```

## .multiagente/verificar.sh (commit, ejecutable)

```bash
#!/usr/bin/env bash
set -euo pipefail
npx tsc --noEmit
npx eslint . --max-warnings=0
npm test -- --run tests/aceptacion
```

Rápido (<2 min): se ejecuta cada vez que un worker intenta terminar.

## Encargo (prefijo idéntico para todos; lo variable al final)

```
Trabajas en un bloque de un desarrollo multiagente. Lee primero HANDOFF.md y el contrato (<rutas>). No cambies el contrato, los tests de aceptación ni nada de .multiagente/protegidos: si algo del contrato no encaja, para y dilo en tu respuesta.
Primer paso obligatorio: registra tus archivos con
  printf '%s\n' <globs mios> > "$(git rev-parse --git-dir)/multiagente-mios"
Sin eso no podrás escribir. Al terminar, .multiagente/verificar.sh debe pasar (se comprueba solo). Haz commit en tu rama.
Responde en ≤150 palabras: rama, archivos tocados, estado de verificar.sh, dudas. Sin código.
Presupuesto de tokens limitado: lee rangos, no archivos enteros; no leas logs grandes.

--- Lo propio de este bloque ---
Objetivo global: <línea de HANDOFF.md>
Bloque: <id> — <desc>
Mios: <globs>
Tests del bloque: <comando>
Notas: <puerto/BD propios, referencias a imitar>
```
