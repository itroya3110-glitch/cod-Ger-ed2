# Workflow — Código Germinación

Proceso de punta a punta. Las fases son las de `docs/CHECKLIST.md`; el orden canónico de tareas vive en `docs/RECETA_MENOS_REWORK.md` y el backlog en `docs/TASKS.md`.

**Puerta DONE:** `docs/RECETA_MENOS_REWORK.md` §Puerta DONE (canónica; no se copia aquí).  
`N/A` en cualquier fase: siempre con **motivo escrito** en `CHECKLIST.md` + `docs/evidencias/REGISTRO.md`.

## Tabla resumen

| Fase | Artefacto | Puerta para pasar | Frase |
|---|---|---|---|
| 0 Preparación | Repo + `.gitignore` + `.env` fuera del repo | Repo recuperable, sin secretos | — |
| 1 Descubrimiento | Clarify + G/W/T + §6.1 + Actor UX | Clarify OK + G/W/T + challenge (o N/A) + UX cerrado | `CG.clarify` · `CG.specify` · `CG.challenge` |
| 2 Plan | Perfil + expediente + `TASKS.md` | Siguiente acción = primera `TODO` | `CG.plan` · `CG.tasks` |
| 2D Datos | `STACK_DB.md` + migraciones + seed + rules/RLS + **T-DATOS** (`CONTRATO_DATOS.md`) | Contrato cerrado + permisos OK en **dev/staging** + smoke cloud desde el dispositivo | `CG.implement` |
| 2V Diseño visual | **T-TEMA**: ficha de tema + galería · **T-UI**: fichas UI + `puedeAbrir` (+ MD si V1) | Tema aprobado en dispositivo + ficha por pantalla + matriz completa | `CG.tasks` |
| 3 Rebanada vertical | T01–T07 (+ T-PUSH, T-OFFLINE) | Flujo real en dispositivo + CI verde + REGISTRO | `CG.implement` |
| 4 Implementación | Módulo cerrado + evidencia | Puerta DONE + Converge | `CG.implement` · `CG.converge` |
| 5 Staging | Despliegue + smoke + aceptación | Staging = producción, sin críticos abiertos | `CG.converge` |
| 6 Producción | Release firmado + rollback probado | Servicio operativo, observable, recuperable | — |
| 7 Cierre | Expediente + manual + lecciones + bitácora | Totales de horas y entregables identificados | — |

## Fase 0 — Preparación

- **Produce:** repo inicializado, `.gitignore` revisado, versiones de SDK/runtime anotadas, `REGISTRO.md` disponible.
- **Decide:** quien opera el repo.
- **Puerta:** primer commit sin secretos.

## Fase 1 — Descubrimiento (Clarify + Specify + Challenge + Actor UX)

- **Produce:** tabla Clarify en `docs/PROJECT_PROFILE.md`; Given/When/Then (3–8, al menos uno “no puede”) en `docs/EXPEDIENTE_TECNICO.md` §5; excepciones de reglas en §6.1 vía `docs/ANALISIS_REGLAS_NEGOCIO.md`; `T-UX` — Actor UX en `docs/ACTOR_UX_UI.md` §§B–D (se cierra **antes** de Plan).
- **Decide:** el responsable de negocio (plataformas, ruta de datos entre las tres del kit, ritmo, fuera de alcance). El agente **recomienda una** ruta con motivo; el dueño decide.
- **Puerta:** Clarify cerrado + G/W/T + challenge (o `N/A` + motivo) + Actor UX sin pasos huérfanos.
- **Frases:** `CG.clarify` → `CG.specify` → `CG.challenge`.

## Fase 2 — Plan

- **Produce:** constitution + rutas V1–V4 / D1–D3 + decisiones cerradas en el perfil; expediente (demo §§1–8, completo §§1–20); `TASKS.md` con T01…; `docs/VERIFICACION.md` con comandos = jobs del remoto; `docs/BITACORA_DESARROLLO.md` abierta.
- **Decide:** el agente propone stack; el responsable cierra. ADR si es costoso de revertir.
- **Puerta:** existe una primera `TODO` ejecutable.
- **Frases:** `CG.plan`, luego `CG.tasks` solo para ajustar backlog.

## Fase 2V — Diseño visual (condicional)

> Va **después** de 2D: la ficha UI se escribe contra el contrato de datos, no contra supuestos.

- **Produce:** `T-TEMA` — tema visual (`docs/TEMA_VISUAL.md`): cuestionario respondido, ficha de tema, tema en un solo archivo y **galería de componentes aprobada en el dispositivo**. Luego `T-UI` — Actor UI (`docs/ACTOR_UX_UI.md` §E): principios, **una ficha UI por pantalla** con `Cómo se llega`, matriz `puedeAbrir` (§F), checklist §G. V1 → `docs/stitch/PANTALLAS_PARA_STITCH.md` (MD-first, sin MCP ni ID); V2 diseño externo; V3 tokens/UI estándar; V4 sin UI (`N/A` + motivo).
- **Decide:** el dueño decide el tema sobre preguntas concretas (el agente propone con motivo si no hay preferencia); el Actor UI no inventa pantallas ni roles (handoff 1:1 desde UX).
- **Puerta:** ninguna pantalla se maqueta sin tema cerrado, sin su ficha UI **y** sin el contrato de datos de sus entidades (reglas `23`, `20` y `21`).

## Fase 2D — Datos

- **Produce:** `T-DATOS` — contrato de datos en `docs/CONTRATO_DATOS.md` (entidades, campos, estados con copy por app, permisos por rol, repositorio y proveedor, comportamiento offline); `docs/database/STACK_DB.md`, migraciones versionadas, seed sintético, rules/RLS; la ruta elegida (D1 Firebase nube / D2 Supabase nube / D3 hosting web) sigue `docs/database/CAMINO_POR_STACK.md` y el pre-flight de `docs/database/CONECTAR_BD.md`.
- **Decide:** responsable técnico; entorno de **dev en la nube** separado de producción (sin emulador ni stack local).
- **Puerta:** contrato §G cerrado; pruebas positivas y negativas de permisos pasan contra dev/staging; 1 smoke desde el dispositivo del perfil.

## Fase 3 — Rebanada vertical

- **Produce:** T01 scaffold → T02 CI → T03/T04 seed+smoke → T05 auth+tests núcleo → T-DATOS → T-TEMA → T-UI → T06 flujo crítico → T-PUSH / T-OFFLINE (si dual-app o Android APK) → T07 auto-update (si APK directo).
- **Decide:** el agente ejecuta una sola `TODO`; el responsable acepta el smoke.
- **Puerta:** flujo real en el dispositivo del perfil, pipeline verde, fila PASS en REGISTRO, push/offline PASS o `N/A` + motivo.
- **Frase:** `CG.implement`.

## Fase 4 — Implementación por módulo

- **Produce:** módulo cerrado + tests del núcleo tocado + evidencia + auditoría de pantalla en `docs/AUDITORIA_VISUAL.md`.
- **Decide:** el agente implementa; Converge lo cierra.
- **Puerta:** puerta DONE + checklist Converge de `docs/TASKS.md`.
- **Frases:** `CG.implement` → `CG.converge`.

## Fase 4E — T-E2E (Patrol), último paso técnico

- **Produce:** un recorrido por rol contra **dev/staging con seed**, las **capturas de los manuales** (`docs/manual/MANUAL_POR_ROL.md`), fila PASS en REGISTRO, Patrol retirado y **release final publicado** sin el plugin.
- **Decide:** se abre solo con los módulos en Converge y las pantallas estables; el dueño puede renunciar con `N/A` + motivo.
- **Puerta:** recorridos verdes + capturas archivadas + Patrol fuera + release final publicado. Jamás contra producción (**3.29**).

## Fase 5 — Staging y aceptación

- **Produce:** despliegue reproducible, migraciones aplicadas, smoke del flujo crítico, pruebas de roles/abuso, observabilidad activa.
- **Decide:** usuario responsable acepta criterios funcionales.
- **Puerta:** staging representa producción y no hay defectos críticos abiertos.

## Fase 6 — Producción

- **Produce:** artefacto firmado y versionado, backup previo, plan de rollback, smoke post-despliegue.
- **Decide:** aprobación explícita antes de desplegar.
- **Puerta:** servicio operativo, observable y recuperable.

## Fase 7 — Cierre

- **Produce:** expediente que refleja lo construido, **manual por rol con las capturas de T-E2E** (`docs/manual/MANUAL_POR_ROL.md`), runbook, `docs/LECCIONES_APRENDIDAS.md`, bitácora con **totales de horas**, riesgos y deuda con responsable/fecha.
- **Decide:** responsable del proyecto acepta entregables.
- **Puerta:** release etiquetado y artefactos identificados.

## Qué NO hacer

- Saltarse una puerta “porque es rápido”: se paga en rework.
- Maquetar una pantalla sin ficha UI ni fila en la matriz `puedeAbrir` (pantalla huérfana).
- Marcar `DONE` sin fila PASS en `docs/evidencias/REGISTRO.md` (fail closed).
- Declarar “listo para probar” con el APK solo en `build/` cuando el canal es APK directo.
- Cerrar rebanada dual-app/APK sin T-PUSH y T-OFFLINE (`docs/OFFLINE.md`, `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`).
- Escribir `N/A` sin motivo.
- Abrir T08+ de feature en ritmo demo (`docs/MODO_DEMO.md`).
- Implementar más de una `TODO` a la vez.
