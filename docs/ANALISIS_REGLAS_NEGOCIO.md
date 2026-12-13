# Análisis de reglas de negocio — `CG.challenge`

Herramienta para **cuestionar** las reglas del flujo crítico antes de programarlas. Barata aquí, cara después.

**Cuándo:** después de `CG.specify` (G/W/T listos) y **antes** de `CG.plan`.  
**Salida:** tabla de §F copiada en `docs/EXPEDIENTE_TECNICO.md` §6.1.  
**Alcance:** solo reglas del **flujo crítico**. En demo, máximo ~6 reglas (`docs/MODO_DEMO.md`).  
Puerta DONE: `docs/RECETA_MENOS_REWORK.md` §Puerta DONE.

## Para qué sirve

- Convierte frases sueltas del cliente en reglas verificables (o en preferencias descartables).
- Descubre permisos y estados que faltan **antes** de la matriz `puedeAbrir` (`docs/ACTOR_UX_UI.md`) y de rules/RLS.
- Añade los G/W/T “no puede” que casi siempre faltan en `CG.specify`.

`N/A` solo si el flujo **no** tiene restricciones por rol ni por estado — con motivo escrito en §6.1 y en `docs/CHECKLIST.md`.

## Cómo ejecutarlo

1. Listar las reglas del flujo crítico (una frase cada una, sin adornos).
2. Pasar cada regla por la batería §D. Anotar solo lo que cambia algo.
3. Cerrar cada regla como **Confirmada** o **Excepción** con quién lo decide.
4. Volcar la tabla §F en el expediente §6.1 y crear/ajustar los G/W/T afectados.
5. Si aparece un rol o pantalla nueva: se actualiza el Actor UX **antes** que la UI.

## C) Reglas candidatas

| # | Regla (1 frase) | Origen | ¿Toca el flujo crítico? |
|---:|---|---|---|
| RN1 | _(pendiente — ej. genérico: solo el rol operativo cambia el estado de un pedido)_ | _(cliente / expediente / sesión)_ | ☐ Sí ☐ No |
| RN2 | _(pendiente)_ | _(pendiente)_ | ☐ Sí ☐ No |
| RN3 | _(pendiente)_ | _(pendiente)_ | ☐ Sí ☐ No |

## D) Batería de desafío (10 preguntas)

Aplicar a cada regla. Respuesta corta; si la respuesta es “no sé”, es una decisión pendiente, no una regla.

| # | Pregunta | Qué destapa |
|---:|---|---|
| 1 | ¿Quién puede hacerlo y quién **no**? | Roles, matriz `puedeAbrir`, caso “no puede” |
| 2 | ¿Qué pasa si el estado **ya cambió** antes de la acción? | Transiciones válidas, carreras |
| 3 | ¿Se puede **deshacer**? ¿Hasta cuándo y quién? | Reversibilidad, auditoría |
| 4 | ¿Qué pasa **sin red**? | Offline honesto (`docs/OFFLINE.md`) |
| 5 | ¿Qué pasa si **dos usuarios** actúan a la vez? | Concurrencia, bloqueo, último gana |
| 6 | ¿Qué pasa si el dato llega **vacío o duplicado**? | Validación, idempotencia |
| 7 | ¿**Quién paga el error** si la regla falla? | Impacto real, prioridad |
| 8 | ¿Es **regla** o **preferencia**? | Lo opinable no bloquea la rebanada |
| 9 | ¿**Caduca** o cambia con el tiempo/turno/temporada? | Fechas, vigencias, configuración |
| 10 | ¿Aplica a **todos los roles** o solo a algunos? | Excepciones por rol |

Extras cuando aplican: ¿genera notificación? (`docs/specs/MODULO_NOTIFICACIONES_PUSH.md`) · ¿cambia copy de estado visible en ambas apps? · ¿deja rastro para auditar?

## E) Preguntas abiertas (bloquean Plan)

| # | Pregunta | Quién responde | Fecha límite |
|---:|---|---|---|
| Q1 | _(pendiente)_ | _(pendiente)_ | _(aaaa-mm-dd)_ |
| Q2 | _(pendiente)_ | _(pendiente)_ | _(aaaa-mm-dd)_ |

## F) Salida (se copia al expediente §6.1)

| Regla | ¿Confirmada o excepción? | Quién decide | Efecto en G/W/T | Efecto en permisos |
|---|---|---|---|---|
| _(RN1)_ | ☐ Confirmada ☐ Excepción | _(pendiente)_ | _(nuevo/ajustado G/W/T, incl. “no puede”)_ | _(rol, matriz `puedeAbrir`, rules/RLS)_ |
| _(RN2)_ | ☐ Confirmada ☐ Excepción | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |
| _(RN3)_ | ☐ Confirmada ☐ Excepción | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |

Fila de ejemplo **genérico** (borrar al usar): _"El rol operativo no puede cancelar un pedido ya entregado"_ → Confirmada → responsable de operación → añade G/W/T “no puede” → oculta la acción para ese estado y se refuerza en rules/RLS.

## G) Cierre del challenge

- [ ] Todas las reglas del flujo crítico pasaron la batería.
- [ ] Cada excepción tiene responsable y efecto declarado.
- [ ] Los G/W/T nuevos están en el expediente §5 (al menos un “no puede”).
- [ ] Los efectos en permisos están reflejados en `docs/ACTOR_UX_UI.md` §F.
- [ ] Tabla §F copiada en el expediente §6.1 (o `N/A` + motivo).
- [ ] `docs/CHECKLIST.md` Fase 1 sincronizado.
