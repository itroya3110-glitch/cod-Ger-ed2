# Bitácora de desarrollo

Registro de sesiones reales: retrospectiva + base de cobro. Se abre en `CG.plan` y se actualiza en **cada** sesión.  
El total alimenta el cierre (Fase 7 de `docs/CHECKLIST.md`, expediente §20).  
Puerta DONE: `docs/RECETA_MENOS_REWORK.md` §Puerta DONE.

**Proyecto:** _(pendiente)_ · **Tarifa / unidad de cobro:** _(pendiente)_

## Reglas

1. **Una fila = una ejecución real.** Si no se trabajó, no hay fila.
2. **No inventar minutos.** Inicio y fin observados; si no se anotó, escribir `_(sin registro)_`, no un estimado.
3. Tareas tocadas: IDs de `docs/TASKS.md` (`T01`, `T-UX`, `T-PUSH`…). Sin ID = trabajo no planificado; anotarlo igual.
4. Resultado: qué quedó comprobable, no qué se intentó. La evidencia va en `docs/evidencias/REGISTRO.md`.
5. Bloqueos: causa real (CLI, permisos, decisión pendiente, dispositivo). Si se repite, es candidato a ficha en `docs/LECCIONES_APRENDIDAS.md`.
6. Cada sesión cierra con **1 error / 1 acierto**.
7. Totales acumulados al final; se recalculan al cerrar cada sesión **con el script**, no a mano: `.\scripts\bitacora_totales.ps1` compara la suma de las filas con la fila `TOTAL` y avisa si no cuadran (o si Inicio–Fin no da los minutos escritos); `-Actualizar` reescribe `TOTAL` y la tabla «Totales para cierre». Las filas `_(sin registro)_` no se estiman ni suman.
8. Prohibido: nombres de personas ajenas al equipo, secretos, datos de clientes.

## Sesiones

| Fecha | Sesión | Inicio | Fin | Minutos | Tareas tocadas (T0x) | Resultado | Bloqueos |
|---|---:|---|---|---:|---|---|---|
| _(aaaa-mm-dd)_ | 1 | _(hh:mm)_ | _(hh:mm)_ | _(0)_ | _(T01)_ | _(pendiente)_ | _(ninguno)_ |
| _(aaaa-mm-dd)_ | 2 | _(hh:mm)_ | _(hh:mm)_ | _(0)_ | _(T02)_ | _(pendiente)_ | _(pendiente)_ |
| _(aaaa-mm-dd)_ | 3 | _(hh:mm)_ | _(hh:mm)_ | _(0)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |
| **TOTAL** | — | — | — | **_(0)_** | — | **_(0)_ h acumuladas** | — |

Fila de ejemplo **genérico** (borrar al usar): `2026-01-01 | 1 | 09:00 | 10:30 | 90 | T01, T02 | Scaffold corriendo + pipeline verde | Ninguno`.

## Minutos por bloque (para saber dónde se va el tiempo)

Una fila por bloque del orden canónico (`docs/RECETA_MENOS_REWORK.md`). Se suma lo dedicado al bloque **aunque abarque varias sesiones**: es lo que permite decidir qué puerta acortar y cuál dejar como está.

| # | Bloque | Minutos reales | ¿Hubo rework? | Nota |
|---|---|---:|---|---|
| 1 | Clarify + perfil | _(0)_ | ☐ | |
| 2 | Specify (G/W/T) + Challenge | _(0)_ | ☐ | |
| 3b | **T-UX** Actor UX | _(0)_ | ☐ | |
| 4 | Plan + TASKS | _(0)_ | ☐ | |
| 5 | T01 scaffold + T02 CI | _(0)_ | ☐ | primera CI verde: coste real de arranque |
| 6 | T03/T04 datos + smoke | _(0)_ | ☐ | |
| 7 | T05 auth + tests del núcleo | _(0)_ | ☐ | |
| 8 | **T-DATOS** contrato de datos | _(0)_ | ☐ | |
| 8b | **T-TEMA** tema + galería | _(0)_ | ☐ | incluye las preguntas al dueño |
| 9 | **T-UI** fichas + `puedeAbrir` | _(0)_ | ☐ | |
| 10 | T06 flujo crítico en dispositivo | _(0)_ | ☐ | |
| 11-12 | T-PUSH + T-OFFLINE | _(0)_ | ☐ | o `N/A` + motivo |
| 13 | T07 auto-update + publicación | _(0)_ | ☐ | |
| 14 | **Módulos de feature** (T08+: cada rebanada tras el flujo crítico) | _(0)_ | ☐ | una nota por módulo; sin esta fila el trabajo de features no aparece en ningún bloque |
| — | Tests de dominio y cobertura (control 2b) | _(0)_ | ☐ | minutos de escribir tests, aparte del bloque |
| — | **Corrección de errores** (todo lo no planificado) | _(0)_ | — | si supera al resto, el molde falló antes |

Lectura honesta: si el rework está marcado en 10 (flujo crítico), casi siempre el tiempo se ahorraba en 8 o 9. Si el bloque de corrección de errores crece, la respuesta no es "programar más rápido": es apretar la puerta anterior.

## Cierre por sesión (1 error / 1 acierto)

### Sesión 1 — _(aaaa-mm-dd)_

- **Error:** _(pendiente — qué costó tiempo y por qué)_
- **Acierto:** _(pendiente — qué repetir)_
- **¿Ficha nueva en `docs/LECCIONES_APRENDIDAS.md`?** ☐ Sí ☐ No — _(motivo)_

### Sesión 2 — _(aaaa-mm-dd)_

- **Error:** _(pendiente)_
- **Acierto:** _(pendiente)_
- **¿Ficha nueva en `docs/LECCIONES_APRENDIDAS.md`?** ☐ Sí ☐ No — _(motivo)_

### Sesión 3 — _(aaaa-mm-dd)_

- **Error:** _(pendiente)_
- **Acierto:** _(pendiente)_
- **¿Ficha nueva en `docs/LECCIONES_APRENDIDAS.md`?** ☐ Sí ☐ No — _(motivo)_

## Totales para cierre

| Concepto | Valor |
|---|---|
| Sesiones registradas | _(0)_ |
| Minutos totales | _(0)_ |
| Horas totales (minutos ÷ 60) | _(0)_ |
| Sesiones con bloqueo | _(0)_ |
| Fichas de lecciones añadidas | _(0)_ |

- [ ] Todas las ejecuciones tienen fila (inicio/fin/minutos).
- [ ] Tabla de minutos por bloque completa y cuadrada con el total de sesiones.
- [ ] Total recalculado y coherente con las filas (`.\scripts\bitacora_totales.ps1` en exit 0).
- [ ] 1 error / 1 acierto por sesión.
- [ ] Total volcado en `docs/EXPEDIENTE_TECNICO.md` §20 y Fase 7 de `docs/CHECKLIST.md`.
