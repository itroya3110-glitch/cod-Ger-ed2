# Actor UX + Actor UI — método y plantilla

> **Puerta del molde**, en dos tiempos:  
> **`T-UX`** (§§B–D) se cierra después de Specify/Challenge y **antes de Plan**: define roles y flujos.  
> **`T-UI`** (§§E–G) se cierra después del contrato de datos (`T-DATOS`, `docs/CONTRATO_DATOS.md`) y **antes de maquetar**: define las pantallas.  
> Evidencia de cada una: secciones completas + checklist §G; fila en `docs/evidencias/REGISTRO.md`.  
> Regla: `.cursor/rules/20-actor-ux-ui.mdc`. Sin código: esto es producto, no implementación.

## Por qué está aquí

Evita los tres retrabajos más caros del kit:

- Pantalla implementada pero **huérfana** (nadie llega a ella) — lecciones **4.9**, **4.10**.
- Controles que el rol no puede ejecutar, o placeholders “próximamente” — **1.10**, **1.13**.
- Estados del dominio con **copy distinto** entre cliente y ops (el dueño ve “Recibido” y la planta “Pendiente”) — **1.16**, `docs/OFFLINE.md`.

## Quién hace qué (orden obligatorio)

| Orden | Actor | Entrega | Regla de oro |
|---:|---|---|---|
| 1 | **Actor UX** (`T-UX`) | Inventario de roles + ficha UX por rol + síntesis de rediseño | No inventar roles. **Modos ≠ roles** del proveedor de identidad. |
| 2 | *(contrato de datos, `T-DATOS`)* | Entidades, campos, estados, permisos, repo+proveedor | `docs/CONTRATO_DATOS.md`. La ficha UI se escribe contra datos reales, no supuestos. |
| 3 | **Actor UI** (`T-UI`) | Principios + ficha UI por pantalla del flujo UX + matriz `puedeAbrir` + checklist | Solo pantallas y roles que el UX ya nombró. Handoff 1:1. |

El Actor UI **no inventa** pantallas, roles ni flujos. Si falta algo, se vuelve al Actor UX.

## Cómo usar

1. Rellenar **A) Entrada** (fuentes: `PROJECT_PROFILE` / Clarify / expediente / bitácora).
2. Rellenar **B) Inventario de roles** separando modos de sesión de roles reales.
3. Una ficha **C)** por rol (y por modo documentado).
4. **D) Síntesis de rediseño** priorizada.
5. Con el UX cerrado: **E) Plantilla UI** (principios + una ficha por pantalla del flujo).
6. **F) Matriz `puedeAbrir`**.
7. **G) Checklist de cierre** antes de implementar.
8. **H) Reglas anti-deriva** en cada revisión.

**Encaje con el resto del molde:** el flujo UX alimenta el MD de pantallas (Stitch MD-first, regla `07`) y la navegación por rol; la matriz `puedeAbrir` alimenta rules/RLS y la auditoría de navegación; el copy de estados alimenta push (`docs/specs/MODULO_NOTIFICACIONES_PUSH.md`) y offline (`docs/OFFLINE.md`).

---

## A) Entrada del proyecto

| Campo | Valor |
|---|---|
| Nombre del proyecto | `[rellenar]` |
| Apps en alcance | ☐ Cliente · ☐ Operación/ops · ☐ Ambas · ☐ Web · ☐ Móvil · ☐ Otro: `[rellenar]` |
| Plataforma(s) | `[rellenar]` |
| Moneda / país (si aplica) | `[rellenar]` |
| Fuentes de verdad | ☐ `PROJECT_PROFILE` · ☐ Clarify · ☐ Expediente · ☐ Bitácora · ☐ Otro: `[rellenar]` |
| Fuera de alcance de este documento | Código, PRs, implementación técnica, flujos no descritos en UX |
| Fecha / autor | `[rellenar]` |

**Notas de contexto:** `[rellenar — dominio, restricciones, offline, pagos]`

---

## B) Inventario de roles

- **Rol** = identidad de producto con permisos (cliente, admin, ventas, repartidor…).
- **Modo** = estado de sesión o de UI (invitado / no autenticado / preview). **No** es un rol del proveedor de identidad.
- No crear roles “por comodidad” cuando en realidad es un **camino de UI**: documentar el camino.

| Rol (o modo) | Tipo | App | Objetivo principal | Fuera de alcance (qué no ve / no hace) |
|---|---|---|---|---|
| `[rellenar]` | ☐ Rol · ☐ Modo | `[rellenar]` | `[rellenar]` | `[rellenar]` |
| `[rellenar]` | ☐ Rol · ☐ Modo | `[rellenar]` | `[rellenar]` | `[rellenar]` |
| `[rellenar]` | ☐ Rol · ☐ Modo | `[rellenar]` | `[rellenar]` | `[rellenar]` |

**Alias / nombres confusos del negocio:**

| Nombre en conversación | Se trata como | Nota |
|---|---|---|
| `[rellenar]` | `[rol existente o camino de UI]` | `[rellenar]` |

---

## C) Ficha UX por rol

Repetir una ficha **por cada rol** (y por cada modo documentado, marcando **MODO — no rol** en el encabezado).

### Ficha UX — Rol: `[rellenar]`

| Campo | Contenido |
|---|---|
| App | `[rellenar]` |
| Yo soy | `[primera persona, rol real]` |
| Quiero | `[objetivo en una frase]` |
| Miedo | `[qué fallo evita / qué le da ansiedad]` |
| No ve | `[módulos, datos ajenos, jerga ops, acciones prohibidas]` |
| Terminé cuando | `[criterio observable]` |

**Flujo ordenado (pantalla a pantalla):**

1. `[pantalla]` — `[acción / decisión]`
2. `[pantalla]` — `[acción / decisión]`
3. `[ampliar o acortar según el rol]`

**Criterios de “terminé etapa”:**

- [ ] `[rellenar]`
- [ ] `[rellenar]`

> Cada paso del flujo debe poder escribirse como Given/When/Then del expediente. Si un paso no tiene G/W/T ni `smoke`, falta cerrar Specify.

---

## D) Síntesis de rediseño

| Prioridad | Cambio | Motivo (desde el UX) | App / rol |
|---:|---|---|---|
| 1 | `[rellenar]` | `[rellenar]` | `[rellenar]` |
| 2 | `[rellenar]` | `[rellenar]` | `[rellenar]` |
| 3 | `[rellenar]` | `[rellenar]` | `[rellenar]` |

**Regla:** cada prioridad mapea a pantallas del flujo UX. Si no mapea, no entra aquí (ni se convierte en wishlist técnica).

---

## E) Actor UI

### E0. Principios transversales

**Densidad**

| App | Densidad | Notas |
|---|---|---|
| Cliente / consumidor | `[p. ej. cómoda, taps grandes]` | `[rellenar]` |
| Operación / ops | `[p. ej. media-alta, bandejas]` | `[rellenar]` |
| Campo / móvil ops | `[rellenar]` | `[rellenar]` |

**Primario**

- **Un solo** botón primario por pantalla (avance o confirmación del paso).
- Secundarios: outline / texto. Destructivos: estilo de peligro + **confirmación siempre**.
- En el shell: destino activo marcado; menú/tiles solo con lo que `puedeAbrir` permite.

**Estados genéricos (toda pantalla con datos)**

| Estado | UI |
|---|---|
| Vacío | Icono + mensaje corto + CTA opcional. **Honesto** (sin historial falso). |
| Carga | Skeleton o spinner; no fingir datos. |
| Error | Mensaje claro + reintentar / recuperación. |
| Éxito | Feedback breve y transición al siguiente paso. |

**Copy de estados de dominio (1:1 entre apps)**

| Estado interno | Copy cliente | Copy ops |
|---|---|---|
| `[rellenar]` | `[rellenar]` | `[igual o equivalente 1:1]` |
| `[rellenar]` | `[rellenar]` | `[rellenar]` |

Este copy es el mismo que usan las notificaciones push y la UI offline. Un sinónimo distinto por app es un defecto, no un detalle.

**Offline / sync (si aplica):** `[indicador, acciones pendientes de envío; sin inventar pantallas de sync — ver docs/OFFLINE.md]`

**Pagos (si aplica):** `[qué se cobra dónde; qué no ve el cliente]`

### E1. Ficha UI por pantalla

Repetir **una ficha por cada pantalla** nombrada en los flujos UX, en el orden del flujo.

#### Pantalla: `[rellenar]`

| Campo | Contenido |
|---|---|
| Orden en flujo | `[n.° y rol(es)]` |
| App / shell | `[rellenar]` |
| Arriba / Centro / Abajo | `[rellenar]` |
| Botón primario | `[etiqueta exacta]` |
| Secundarios / destructivos | `[rellenar]` |
| Componentes | `[lista, chips, sheet, form, KPI…]` |
| Densidad | `[rellenar]` |
| Copy en pantalla | `[títulos, CTAs, mensajes]` |
| Vacío / carga / error | `[rellenar]` |
| Visibilidad por rol | `[quién la abre; qué se oculta]` |
| Cómo se llega | `[entrada visible: tab, tile, FAB, fila]` |
| Notas anti-deriva | `[sin demo, sin jerga ops…]` |

> `Cómo se llega` es obligatorio: una pantalla sin entrada visible es una pantalla huérfana (**4.10**).
### E2. Shell y navegación

| App | Estructura de shell | Destinos visibles por rol |
|---|---|---|
| `[rellenar]` | `[p. ej. N tabs]` | `[rellenar]` |
| `[rellenar]` | `[p. ej. barra + tiles]` | Ver matriz `puedeAbrir` |

---

## F) Matriz de visibilidad (`puedeAbrir`)

Leyenda: `S` puede abrir · `N` oculto · `R` solo lectura · `W` lectura/escritura · `—` no aplica.

| Pantalla / módulo | Rol A `[ ]` | Rol B `[ ]` | Rol C `[ ]` | Modo invitado |
|---|---|---|---|---|
| `[rellenar]` | `[ ]` | `[ ]` | `[ ]` | `[ ]` |
| `[rellenar]` | `[ ]` | `[ ]` | `[ ]` | `[ ]` |
| `[rellenar]` | `[ ]` | `[ ]` | `[ ]` | `[ ]` |

**Regla:** lo que el rol no puede hacer **se oculta** (no “deshabilitado educativo”), salvo decisión explícita anotada en el UX.

Esta matriz es la fuente de: navegación por rol, `docs/manual/AUDITORIA_NAVEGACION.md` (si existe), rules/RLS y el manual por rol.

---

## G) Checklist de cierre (antes de implementar)

**UX cerrado**

- [ ] Inventario de roles completo; modos etiquetados como **no rol**.
- [ ] Una ficha UX por rol/modo con Yo soy · Quiero · Miedo · Flujo · No ve · Terminé cuando.
- [ ] Flujos pantalla a pantalla sin saltos ni pantallas huérfanas.
- [ ] Cada paso del flujo tiene G/W/T o `smoke` en el expediente.
- [ ] Síntesis de rediseño priorizada y mapeable a pantallas.
- [ ] Estados de dominio 1:1 entre apps (si hay cliente + ops).

**UI cerrado**

- [ ] Principios transversales rellenados (densidad, primario, estados, copy).
- [ ] Una ficha UI por pantalla del flujo (sin pantallas inventadas) con `Cómo se llega`.
- [ ] Un solo botón primario por pantalla.
- [ ] Vacío / carga / error definidos; vacíos honestos (sobre todo en modo invitado).
- [ ] Matriz `puedeAbrir` completa y coherente con el “No ve” del UX.
- [ ] Shell filtrado por rol.
- [ ] Sin demos, seeds visibles ni atajos de QA en UI de producción.
- [ ] Sin jerga de operación en la app cliente.
- [ ] Destructivos con confirmación.

**Checklist visual rápido (1–8)**

1. [ ] Jerarquía clara: un primario visible.
2. [ ] Densidad adecuada al contexto.
3. [ ] Copy corto, en español del producto, sin sinónimos de estado inventados.
4. [ ] Vacíos honestos + CTA útil.
5. [ ] Carga sin datos falsos; error con recuperación.
6. [ ] Visibilidad por rol aplicada en shell y en acciones de fila.
7. [ ] Confirmación en acciones destructivas o irreversibles.
8. [ ] Estados de dominio coherentes entre apps.

---

## H) Reglas anti-deriva (obligatorias)

1. **No inventar roles.** Solo los del inventario; los alias se documentan, no se convierten en roles.
2. **Modos ≠ roles.** Invitado / no autenticado / preview = modo de sesión.
3. **No inventar pantallas.** El Actor UI solo especifica lo que el Actor UX nombró.
4. **Estados 1:1.** Mismo significado y mismo copy visible entre apps, salvo excepción documentada.
5. **Un primario por pantalla.**
6. **Ocultar lo no permitido**, no deshabilitarlo “para que sepa que existe”.
7. **Sin jerga ops en la app cliente.**
8. **Vacíos honestos**, sobre todo en modo invitado: no fingir historial.
9. **Demos prohibidas en UI de producción** (sin “reiniciar demo”, seeds visibles ni botones de laboratorio).
10. **Reglas de negocio respetadas** (p. ej. pago en visita): no inventar un checkout contradictorio.
11. **Handoff 1:1.** Si la UI necesita una pantalla nueva, primero se actualiza el UX.
12. **Síntesis acotada.** Prioridades mapeables; no wishlist técnica disfrazada de UX.

## Decisiones repetibles

| Decisión | Hacer | No hacer |
|---|---|---|
| Roles | Inventario cerrado desde fuentes | Inventar un rol cuando es un camino de UI |
| Modos | Documentar como modo | Mezclarlo con claims del proveedor de identidad |
| Estados | Una tabla de copy compartida | Sinónimos distintos por app |
| Primario | Uno por pantalla | Dos CTAs compitiendo |
| Permisos | Ocultar | Mostrar deshabilitado sin decisión UX |
| Cliente | Lenguaje de consumidor | Jerga de planta |
| Invitado | Vacío + CTA de cuenta | Historial falso |
| Producción | UI limpia | Demos / seeds / atajos de QA |
| Alcance UI | Solo lo del UX | “Ya que estamos”, añadir pantallas |

---

## Ejemplo del proyecto

El relleno de ejemplo **no vive en el molde**: se guarda en el propio proyecto (expediente o `docs/design/`) y se marca como ejemplo. Aquí solo va la plantilla genérica, sin nombres de cliente ni datos sensibles.
