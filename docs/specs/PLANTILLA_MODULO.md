# Plantilla de spec por módulo

> Copiar como `docs/specs/MODULO_<NOMBRE>.md` y rellenar.  
> **Obligatoria solo en proyecto completo.** En ritmo demo los Given/When/Then viven en `docs/EXPEDIENTE_TECNICO.md` (`docs/MODO_DEMO.md`).  
> Se rellena **antes** de implementar. Puerta `DONE`: `docs/RECETA_MENOS_REWORK.md`.

**Módulo:** _(pendiente)_ · **Fecha:** _(pendiente)_ · **Tarea en `docs/TASKS.md`:** _(pendiente)_

## 1. Objetivo de negocio

_(una frase: qué problema resuelve y para quién)_

## 2. Roles implicados

| Rol | App | Qué hace en este módulo | Qué no ve |
|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |

Solo roles del inventario de `docs/ACTOR_UX_UI.md` (§B); los modos van marcados como **modo, no rol**.

## 3. Entradas y salidas

| Tipo | Qué | Origen / destino |
|---|---|---|
| Entrada | _(pendiente)_ | _(pendiente)_ |
| Salida | _(pendiente)_ | _(pendiente)_ |

## 4. Contrato de datos

Entidades y campos que este módulo lee o escribe. Contrato global: `docs/CONTRATO_DATOS.md`.

| Entidad | Campo | Tipo | Obligatorio | Quién escribe | Nota |
|---|---|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | sí/no | _(pendiente)_ | _(pendiente)_ |

- [ ] Campos nuevos añadidos también a `docs/CONTRATO_DATOS.md`; dueño del dato definido.

## 5. Reglas y validaciones

| # | Regla | Validada en | Mensaje si falla |
|---:|---|---|---|
| 1 | _(pendiente)_ | UI / servidor / ambas | _(pendiente)_ |

Excepciones del `CG.challenge`: `docs/ANALISIS_REGLAS_NEGOCIO.md`.

## 6. Given / When / Then

Mínimo **3**, con al menos un caso **“no puede”**.

**G/W/T 1 — camino feliz**  
Dado _(pendiente)_ · Cuando _(pendiente)_ · Entonces _(pendiente)_

**G/W/T 2 — validación / error**  
Dado _(pendiente)_ · Cuando _(pendiente)_ · Entonces _(pendiente)_

**G/W/T 3 — “no puede” (permiso o estado)**  
Dado un rol _(pendiente)_ sin permiso · Cuando intenta _(pendiente)_ · Entonces **se le deniega** y _(no ve la opción / recibe mensaje claro)_

## 7. Estados y transiciones

| Estado interno | Desde | Hacia | Quién lo cambia | Copy app cliente | Copy app ops |
|---|---|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(igual o equivalente 1:1)_ |

El copy es el **mismo** en UI, push y offline. Un sinónimo distinto por app es un defecto.

## 8. Pantallas implicadas

| Pantalla | Rol(es) | Ficha UI | Cómo se llega |
|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | `docs/ACTOR_UX_UI.md` §E1 | _(pendiente)_ |

Sin ficha UI no se maqueta (`T-UI`), y sin contrato de datos tampoco (`T-DATOS`, `docs/CONTRATO_DATOS.md`). Auditorías: `docs/AUDITORIA_VISUAL.md`, `docs/manual/AUDITORIA_NAVEGACION.md`.

## 9. Permisos por rol

Leyenda: `R` lectura · `W` lectura/escritura · `N` oculto · `—` no aplica.

| Acción | Rol A | Rol B | Modo invitado |
|---|---|---|---|
| _(pendiente)_ | `[ ]` | `[ ]` | `[ ]` |

Debe coincidir con la matriz `puedeAbrir` y con reglas/RLS (`docs/SEGURIDAD.md`).

## 10. Comportamiento offline

| Acción | Offline | Qué ve el usuario |
|---|---|---|
| _(pendiente)_ | funciona / se encola / bloqueada | _(pendiente — sin fingir éxito remoto)_ |

Guía y anti-patrones: `docs/OFFLINE.md`. Puerta: `T-OFFLINE` o `N/A` + motivo.

## 11. Notificaciones

| Evento | Quién recibe | Título / cuerpo | Background |
|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(usa el copy de §7)_ | sí/no |

Detalle: `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`. Puerta: `T-PUSH` o `N/A` + motivo.

## 12. Errores y mensajes al usuario

Sin códigos crudos ni `catch` vacío.

| Situación | Mensaje (español, corto) | Recuperación |
|---|---|---|
| Sin red | _(pendiente)_ | _(pendiente)_ |
| Permiso denegado | _(pendiente)_ | _(pendiente)_ |
| Error del servidor | _(pendiente)_ | reintentar |

## 13. Criterios de aceptación

Verificables por otra persona en el dispositivo del perfil.

- [ ] _(pendiente)_
- [ ] _(pendiente)_
- [ ] Caso “no puede” comprobado (positivo **y** negativo).
- [ ] Fila PASS en `docs/evidencias/REGISTRO.md`.

## 14. Fuera de alcance

- _(pendiente — qué no hace este módulo y dónde vive, si vive en algún sitio)_
