# Análisis

## Checklist

Recorre cada punto contra la historia. Lo que la historia resuelve, con su cita. Lo que no, es un hueco: pregunta al usuario o `D<n>`, según la clasificación de SKILL.md. Salta lo que no aplique.

Usuarios y acceso
- Roles, también los implícitos (administrador, invitado, anónimo). ¿Logado, anónimo o ambos?
- Qué ve y qué hace cada rol; qué tiene prohibido.
- ¿Puede alguien ver o cambiar un objeto ajeno cambiando un id en la URL o en la petición? El permiso se comprueba en el servidor.

Datos y reglas
- Por campo: obligatorio, formato, longitud, unidad y decimales. Vacío, solo espacios, emojis, texto muy largo.
- Límites y a qué lado cae el valor exacto ("hasta 5": ¿5 entra?).
- Estados del objeto y del usuario (bloqueado, de baja, sin verificar). Transiciones prohibidas: pagar dos veces, editar algo cancelado.
- Combinaciones de condiciones sin resultado definido.
- Fechas: zona horaria, cambio de hora, fin de mes, 29 de febrero, plazos naturales o hábiles.
- Duplicados y concurrencia: doble clic, dos pestañas, dos usuarios sobre el mismo objeto.
- Mismo nombre para dos cosas (título y ejemplar, evento y plaza): ¿a cuál se refiere cada regla?

Procesos automáticos
- Qué pasa solo (caducar, recordar, cobrar) y cuándo. Cómo se prueba sin esperar.

Fallos
- Servicio externo caído o lento a mitad del flujo. Éxito parcial en los dos sentidos: cobra y no crea, crea y no cobra.
- Sesión caducada, recarga, botón atrás, reintento.
- En cada caso: qué ve el usuario y qué queda guardado.

Ciclo de vida
- Tras crear algo: dónde se consulta, si se edita, cancela o borra, con qué efectos. ¿Se puede deshacer?

Pantallas
- Estados: primera vez (vacío), cargando, error, sin resultados, sin permiso, éxito, muchos datos o textos largos.
- Móvil, teclado, idioma y formatos.
- Notificaciones (email, avisos en pantalla): en qué eventos sí y en cuáles no.

Inexpertos y expertos
- Qué necesita el inexperto para completar la tarea sin ayuda.
- Qué hace el experto a menudo y cómo acelerarlo.

## Formato de los ficheros

Para todos:

- Solo tablas, diagramas Mermaid, casillas y símbolos. Sin párrafos, explicaciones ni "por qué". Celdas de 6 palabras como mucho.
- Símbolos, siempre los mismos: ✅ permitido o pasa · ❌ prohibido o falla · ⚠️ límite o sin comprobar · ⏳ pendiente · 👤 lo decidió el usuario · 🤖 lo decidió Claude · 🟢 🟡 🔴 rapidez de un comando.
- Colores como `#RRGGBB` entre comillas invertidas (GitLab pinta la muestra).
- Secciones sin contenido, fuera.

Contra conflictos de merge, porque varias ramas editan a la vez:

- Filas en orden alfabético, nunca añadidas al final: así dos filas nuevas caen en sitios distintos.
- Tablas sin alinear con espacios: alinear reescribe todas las filas cuando una celda crece.
- Una arista de Mermaid por línea.
- Nada global que se incremente (índices, contadores, numeración compartida). Los IDs de decisión son de cada historia; desde un módulo se citan como `<slug>·D<n>`.
- Una historia edita solo las filas de módulo que cambia, y nunca deja marcas suyas en ellos: lo nuevo se ve en "Cambios" de su fichero.

### `diseno.md`

````markdown
# 🎨 Diseño

| Token | Valor |
|---|---|
| espaciado | 4 · 8 · 16 · 24 · 32 |
| letra | Inter · 14 / 16 / 20 / 28 |
| primario | `#4F46E5` |
| radio | 8 px |
| superficie | `#FFFFFF` |
| texto | `#111827` |

## 🔤 Textos

| Tono | Botones | Errores | Fecha | Moneda |
|---|---|---|---|---|
| tú | Verbo + objeto | Qué pasó + cómo seguir | 25/11/2026 | 12,50 € |

| Concepto | ✅ Usar | ❌ Evitar |
|---|---|---|
| Reserva | Reserva | Booking · cita |
````

### `<modulo>.md`

En "Estados", el diagrama lleva solo las transiciones permitidas: lo que no está dibujado está prohibido.

````markdown
# 📦 Reservas

## 👥 Roles × acciones

| Acción | Admin | Anónimo | Socio |
|---|:-:|:-:|:-:|
| Cancelar reserva ajena | ✅ reservas·D4 | ❌ | ❌ |
| Reservar plaza | ✅ | ❌ reservas·R1 | ✅ |
| Ver clases | ✅ | ✅ | ✅ |

## 🔀 Flujos

```mermaid
flowchart LR
  A[Elegir clase] --> B[Reservar]
  B --> C[Pagar]
  C --> D[✅ Confirmada]
  C -. falla .-> E[❌ Sin reserva ni cobro]
```

## 🔄 Estados

```mermaid
stateDiagram-v2
  [*] --> Pendiente
  Pagada --> Cancelada
  Pendiente --> Cancelada
  Pendiente --> Pagada
```

## 📏 Datos y límites

| Campo | ✅ | ⚠️ Límite | ❌ |
|---|---|---|---|
| Plazas | 1–20 | 20 ✅ · 21 ❌ | 0 · -1 · vacío |
````

### `historias/<AAAA-MM-DD>-<slug>.md`

````markdown
# 2026-11-25 · Reservas

<details><summary>📜 Historia</summary>

<Texto tal como llegó.>
</details>

## 🔁 Cambios

| Módulo | Fila | Antes | Ahora |
|---|---|---|---|
| reservas | Cancelar · Socio | ❌ | ✅ D2 |
| reservas | Lista de espera | — | ✅ |

## ❓ Decisiones

| ID | | Tema | Decisión |
|---|:-:|---|---|
| R1 | 👤 | Anónimo reserva | ❌ Solo socios |
| D1 | 🤖 | Vista de clases | Calendario semanal |

## 🔎 Hallazgos

| Qué | Fuente |
|---|---|
| Calendario con arrastrar | Docs de shadcn/ui |

## 🖥️ Pantallas

| Pantalla | Acción principal | Avanzado | Atajos | Vacío | Carga | Error |
|---|---|---|---|:-:|:-:|:-:|
| Clases | Reservar | Filtros | `/` buscar | ✅ | ✅ | ⚠️ |

## 🧩 Fases

### ✅ F1 · Ver y reservar
- [x] T1 · Ver clases · 🧪 6
- [x] T2 · Reservar · 🧪 9

### ⏳ F2 · Cancelar y lista de espera
- [ ] T3 · Cancelar · 🧪 4
- [ ] T4 · Lista de espera · 🧪 7

## ✔️ Comprobación

| Comando | ⏱️ | Frecuencia |
|---|---|---|
| `npm run build` | 2 min | 🟡 al cerrar fase |
| `npm test` | 45 s | 🟢 cada tarea |

| Fase | Tests | Typecheck · lint · build | Celdas con test | Pantallas 💻 · 📱 | Regresiones |
|---|---|---|---|---|---|
| F1 | ✅ 42/42 | ✅ · ✅ · ✅ | ✅ 18/18 | ✅ 3/3 · ⚠️ 2/3 | ✅ 0 |

⚠️ Sin comprobar: pago real
````
