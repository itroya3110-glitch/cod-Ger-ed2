# Contrato de datos — antes de maquetar

> **Puerta del molde.** Tarea `T-DATOS` en `docs/TASKS.md`. Se cierra **después** del Actor UX y **antes** de la primera pantalla.  
> Regla: `.cursor/rules/21-contrato-de-datos.mdc`. Evidencia: fila en `docs/evidencias/REGISTRO.md`.  
> Existe por la lección **4.6**: maquetar antes de tener modelo, repositorio y proveedor obliga a reescribir la pantalla entera.

## Para qué sirve

La pantalla se construye contra un contrato, no contra una suposición. Sin esto, la UI nace con datos falsos y se reescribe cuando aparece el dato real: cambian los campos, cambia el estado de carga, cambia el error y cambia la navegación.

**Qué cierra esta puerta:** qué entidades existen, qué campos tienen, de dónde salen, quién las puede leer o escribir, qué pasa cuando no hay red y cómo se llaman los estados.

**Qué NO es:** no es el esquema físico completo de la base (eso va en `docs/database/STACK_DB.md`) ni el diseño de la pantalla (eso es `docs/ACTOR_UX_UI.md`). Es el punto donde negocio, datos y UI se ponen de acuerdo.

## A — Entidades del flujo crítico

Solo las del flujo crítico. Si una entidad no aparece en el flujo, no entra todavía.

| Entidad | Para qué existe (1 frase) | Dueño del dato (rol) | Se crea en | Se consulta en |
|---|---|---|---|---|
| _(pendiente)_ | | | | |

## B — Campos por entidad

Una tabla por entidad. `Obligatorio` significa que la app no puede guardar sin ese campo.

### Entidad: `_(nombre)_`

| Campo | Tipo | Obligatorio | Origen (usuario / sistema / cálculo) | Validación | Ejemplo |
|---|---|---|---|---|---|
| `id` | texto | sí | sistema | único | _(pendiente)_ |
| `_(pendiente)_` | | | | | |

Decisiones que hay que tomar aquí y no después:

- [ ] Identificador: ¿lo genera el cliente (permite crear offline) o el servidor?
- [ ] Fechas: ¿hora del dispositivo o del servidor? ¿en qué zona se muestran?
- [ ] Dinero y cantidades: tipo exacto y redondeo. Nunca coma flotante para importes.
- [ ] Campos derivados: ¿se calculan al leer o se guardan? Si se guardan, quién los recalcula.
- [ ] Borrado: ¿se borra de verdad o se marca? Si hay sincronización, marcar (ver `docs/OFFLINE.md`).

## C — Estados y transiciones

El **mismo** estado del dominio tiene un solo nombre técnico y un copy por app. Si el cliente lee "Recibido" y la planta lee "Pendiente", el estado es el mismo y aquí queda escrito (lección **1.16**).

| Estado técnico | Copy app cliente | Copy app ops | Quién lo provoca | Estado siguiente |
|---|---|---|---|---|
| _(pendiente)_ | | | | |

- [ ] Todo estado tiene al menos una transición de entrada y una de salida (o es final, y se dice).
- [ ] Ninguna transición depende de que el usuario "se acuerde": o la dispara una acción o la dispara el sistema.
- [ ] El copy de estados alimenta push (`docs/specs/MODULO_NOTIFICACIONES_PUSH.md`) y las fichas UI.

## D — Permisos por rol

Debe coincidir con la matriz `puedeAbrir` de `docs/ACTOR_UX_UI.md` y con las reglas/RLS de `docs/database/STACK_DB.md`. Si las tres no dicen lo mismo, la app tiene un agujero.

| Entidad | Rol | Leer | Crear | Editar | Borrar | Condición (estado, pertenencia) |
|---|---|---|---|---|---|---|
| _(pendiente)_ | | | | | | |

- [ ] Hay al menos un caso **negativo** por entidad ("este rol no puede") y está probado contra el entorno de **dev** (rules/RLS reales, no simuladas).

## E — Acceso desde la app

| Entidad | Repositorio / servicio | Proveedor de estado | Fuente (remota / local / ambas) | Notas |
|---|---|---|---|---|
| _(pendiente)_ | | | | |

Orden obligatorio antes de la primera pantalla: **modelo → repositorio → proveedor de estado → pantalla**. La pantalla consume el proveedor; no habla con la base directamente.

## F — Comportamiento sin red

Solo si el perfil tiene uso móvil. Puerta de prueba: `docs/OFFLINE.md`. **Patrón de construcción: `docs/ARQUITECTURA_OFFLINE.md`** (obligatorio si hay escritura offline).

| Entidad | Se lee offline | Se escribe offline | Qué ve el usuario mientras está en cola | Al reconectar |
|---|---|---|---|---|
| _(pendiente)_ | | | | |

- [ ] Ninguna UI afirma un resultado remoto que todavía no ocurrió.
- [ ] Cabecera y líneas del mismo documento se sincronizan en un solo intento.
- [ ] Una respuesta vacía del servidor **no** borra datos locales.
- [ ] Si hay escritura offline: el **id lo genera el cliente** (decisión §B) → habilita el upsert idempotente (`client_id = idempotency_key = doc.id`).
- [ ] Persistencia nativa del backend **apagada**; una sola caja local (caché + outbox), no un segundo catálogo (`ARQUITECTURA_OFFLINE.md`).

## G — Checklist de cierre de `T-DATOS`

- [ ] Entidades del flujo crítico listadas (§A).
- [ ] Campos, tipos, obligatoriedad y validaciones por entidad (§B), con las 5 decisiones marcadas.
- [ ] Estados con copy por app y transiciones completas (§C).
- [ ] Permisos por rol coherentes con `puedeAbrir` y con rules/RLS (§D), con un caso negativo.
- [ ] Repositorio + proveedor definidos por entidad (§E).
- [ ] Comportamiento offline decidido (§F) o `N/A` + motivo.
- [ ] Seed sintético que cubre estos campos y estados existe (T03).
- [ ] Fila en `docs/evidencias/REGISTRO.md`.

**Mientras esto no esté cerrado, no se maqueta ninguna pantalla del flujo crítico.** Cambiar el contrato después de tener 5 pantallas cuesta las 5 pantallas.

## Cambios al contrato

Un contrato cerrado puede cambiar: lo que no puede es cambiar en silencio.

| Fecha | Qué cambió | Por qué | Pantallas afectadas | Migración necesaria |
|---|---|---|---|---|
| _(pendiente)_ | | | | |
