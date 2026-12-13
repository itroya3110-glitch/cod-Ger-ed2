# Agente del proyecto — Código Germinación

Este proyecto usa **Código Germinación** para desarrollar aplicaciones de forma ordenada.

## Antes de trabajar

**Siempre:** `docs/CHECKLIST.md` (en qué fase estamos) + `docs/TASKS.md` (siguiente `TODO`) + `docs/RECETA_MENOS_REWORK.md` (orden canónico, **puerta DONE** y límites de tamaño — fuente única).

**Según lo que toques:**

| Si vas a… | Lee antes |
|---|---|
| decidir stack o alcance | `docs/PROJECT_PROFILE.md`, `docs/WORKFLOW.md` |
| arreglar un error o un fallo | **el log primero** (regla `22`, `docs/DIAGNOSTICO_POR_LOGS.md`) — nunca editar código a ciegas |
| implementar cualquier cosa | `docs/LECCIONES_APRENDIDAS.md` (regla `13`) + el expediente / `docs/specs/` (G/W/T) |
| escribir o revisar pruebas | `docs/PRUEBAS_AUTOMATIZABLES.md` (qué se automatiza y qué no) |
| tocar datos o crear entidades | `docs/CONTRATO_DATOS.md` (T-DATOS, regla `21`) |
| elegir colores, tipografía, radios, densidad o animaciones | `docs/TEMA_VISUAL.md` (T-TEMA, regla `23`) — **preguntar, no suponer** |
| maquetar o cambiar una pantalla | `docs/ACTOR_UX_UI.md` (T-UX / T-UI, regla `20`) |
| conectar la nube | `docs/database/CONECTAR_BD.md` + `STACK_DB.md` + `CAMINO_POR_STACK.md` |
| construir offline (escritura sin red) | `docs/ARQUITECTURA_OFFLINE.md` (patrón: id del cliente, caché + outbox, cache-first, merge) + `docs/OFFLINE.md` (puerta T-OFFLINE) |
| publicar el artefacto | `docs/PUBLISH_APK.md` (regla `19`) |

No leas todo el kit en cada turno: lee la fila que aplica.

## Al iniciar un chat nuevo

Pregunta **solo** esto primero:

> **¿Sobre qué aplicativo vamos a trabajar hoy?**

## Máquina Clarify → Converge

| Frase | Paso |
|-------|------|
| `CG.clarify` | Cerrar tabla Clarify del perfil |
| `CG.specify` | Negocio + expediente + MD (sin bloquear por CLI) |
| `CG.challenge` | Cuestionar reglas de negocio → expediente §6.1 |
| `CG.plan` | Stack + `TASKS.md` T01… |
| `CG.tasks` | Solo ajustar backlog |
| `CG.implement` | Solo la siguiente `TODO` |
| `CG.converge` | Cerrar módulo/rebanada (checklist en `TASKS.md`) |

Regla: `.cursor/rules/17-cg-clarify-tasks-converge.mdc`.

## Fases del trabajo

| Fase | Qué hacer | Modo sugerido |
|------|-----------|---------------|
| Descubrimiento | Clarify + Specify (plataforma, nube/local, alcance) | Ask |
| Perfil y arquitectura | Plan: ruta, stack, **TASKS**, expediente | Ask o Agent (docs) |
| Producto (antes de Plan) | **T-UX:** Actor UX — roles, modos, flujo por rol | Ask o Agent (docs) |
| Datos | Pre-flight stack, migraciones, seed, rules/RLS + **T-DATOS** (contrato) | Agent + CLI/MCP |
| Producto (antes de maquetar) | **T-TEMA:** cuestionario de tema + ficha + galería · **T-UI:** ficha por pantalla + matriz `puedeAbrir` | Ask o Agent (docs) |
| Diseño (condicional) | MD Stitch / Figma / UI estándar | Manual/Agent |
| Rebanada vertical | Tareas T01–T0n + **APK en teléfono** | Agent |
| Implementación | Una `TODO` + Converge por módulo | Agent |
| Staging/producción | Desplegar, smoke, rollback | Agent + aprobación |

## Reglas clave

- Responde en español. No inventes secretos.
- **Ante cualquier error: log primero** (regla `22`). Reproducir, leer el error completo, encontrar el **primer** fallo real, enunciar la causa y solo entonces tocar código. Verificar repitiendo el comando que falló. Nada de probar cambios al azar.
- Orden canónico, **puerta DONE** y tamaños: `RECETA_MENOS_REWORK.md` (fuente única; no repetir la tabla en otros docs). **Sin fila PASS en `docs/evidencias/REGISTRO.md` no hay DONE** (fail closed); la fila se escribe con `scripts/registro.ps1`. **Puertas Push + Offline** (T-PUSH / T-OFFLINE) obligatorias en dual-app/APK — regla `18`, `docs/OFFLINE.md`, `docs/specs/MODULO_NOTIFICACIONES_PUSH.md` (N/A solo con motivo).
- **Proyecto completo → toda función de dominio con test** (control 2b): lo que decide, calcula, valida, transforma o coordina estado sale de la tarea con test; se mide con `scripts/cobertura.ps1` sobre las rutas y el umbral del perfil (C13). No test por widget: si una regla vive en un widget, se extrae al dominio (`docs/PRUEBAS_AUTOMATIZABLES.md`).
- **Contrato de datos antes de maquetar** (`docs/CONTRATO_DATOS.md`, regla `21`): modelo → repositorio → proveedor → pantalla. Nunca UI contra datos inventados.
- **V1 Stitch:** MD-first; regla `07-stitch-md-implementacion`. Sin MCP/ID. HTML manual solo al final del visual.
- Al descubrir: **plataforma(s)** y **nube vs solo local** antes de stack detallado.
- **Android APK directo → auto-update obligatorio** (regla `12`) y **publicar al cerrar rebanada o al anunciar prueba en el teléfono** (regla `19`), agrupando el turno en un solo publish. Prueba en teléfono físico (no Chrome/AVD como estándar). El APK solo en `build/` no cuenta.
- **Datos: siempre nube directa.** Tres rutas y solo tres: **D1 Firebase nube**, **D2 Supabase nube**, **D3 hosting web** (`CAMINO_POR_STACK.md`). **No** emulador de Firebase ni `supabase start`: se trabaja contra un proyecto/branch de **dev** separado de producción. Al arrancar, el agente **recomienda una** con motivo en una frase; el dueño decide o impone otra.
- **E2E (Patrol) es el último paso del proyecto** (`T-E2E`), no una puerta de cada tarea: contra dev/staging con seed, jamás producción (**3.29**), con respaldo previo (**4.25**), fila PASS en REGISTRO, capturas para los manuales en la misma corrida, y después quitar Patrol + build release final + publicar (**2.10**, regla `19`).
- **Actor UX (antes de Plan) → contrato de datos → tema → Actor UI (antes de maquetar)** (`docs/ACTOR_UX_UI.md`, regla `20`): roles/modos (modos ≠ roles), flujo por rol, ficha UI por pantalla con `Cómo se llega`, matriz `puedeAbrir`, copy de estados 1:1 entre apps. El Actor UI no inventa pantallas ni roles.
- **Tema antes de pantallas** (`docs/TEMA_VISUAL.md`, regla `23`, tarea `T-TEMA`): lo que decide si la app se ve bien es el tema, no las pantallas dibujadas una a una. Se **pregunta** contexto real de uso, marca, color, tipografía, forma, densidad, movimiento y accesibilidad; si el dueño no tiene preferencia, se propone con motivo y se anota como decisión. Evidencia = **galería de componentes aprobada en el dispositivo del perfil**. Después, ninguna pantalla cablea color/tamaño/radio.
- Una pantalla a la vez: implementar → auditar en dispositivo → siguiente.
- Tamaño: una tarea cabe en una sesión; un módulo, máx. 6 tareas; Converge, máx. 5 minutos. Si no cabe, se parte.
- Bitácora: `docs/BITACORA_DESARROLLO.md` cada sesión.
- Evidencia en `REGISTRO.md`; sync `CHECKLIST.md`.
- **Expediente técnico siempre** (demo §§1–8, 9–16 N/A con motivo — `docs/MODO_DEMO.md`; completo §§1–20). Specs sueltos obligatorios solo en proyecto completo.
- **CI obligatoria en el remoto del perfil: GitHub Actions o GitLab CI** (marcar uno). Plugin GitHub y/o GitLab según elección. CD opcional (`docs/CI_CD.md`).
- Lecciones según plataforma; actualizar al cierre (`13`).

## Stitch (solo MD + HTML manual)

1. Generar `docs/stitch/PANTALLAS_PARA_STITCH.md` (plantilla `PLANTILLA_EJEMPLO.md`).
2. Implementar UI desde ese MD.
3. Usuario puede pegar el MD en Stitch en paralelo.
4. Al terminar el visual: si prefiere Stitch, pasa **HTML a mano** → adaptar.
5. **No** pedir ID ni usar MCP Stitch. Ver `COMO_USAR_EN_STITCH.md` y regla `07-stitch-md-implementacion`.

## Base de datos

`STACK_DB.md` + `CONECTAR_BD.md` + `CAMINO_POR_STACK.md` (D1/D2/D3, siempre nube).  
CLI Firebase / Supabase MCP+CLI / MySQL. Secretos solo en `.env`.

## Auto-actualización de APK (obligatoria si hay APK directo)

Si el proyecto incluye **Android con distribución por APK** (fuera de Play): el módulo auto-update es **obligatorio** (regla `12`) — Firebase Remote Config + Storage **o** Supabase `app_config` + Storage. **Fuente de verdad:** `versionCode` / `PackageInfo.buildNumber` vs `version_code` remoto; semver `latest_version` solo si `version_code` es null. Tras descargar, SHA-256 hex minúsculas: si el `sha256` remoto no está vacío y no coincide, borrar y no instalar. El teléfono es el entorno de prueba continuo. **No** Google Play; no-op en iOS. Si no hay canal APK: `N/A` en checklist.

## Cierre

- `EXPEDIENTE_TECNICO.md`, manual por rol, lecciones, **bitácora con totales de horas**.

## Archivos importantes

- `EMPEZAR_AQUI.md`, `LEEME.md`, `docs/WORKFLOW.md`, `docs/CHECKLIST.md`
- `docs/PROJECT_PROFILE.md`, `docs/TASKS.md`, `docs/RECETA_MENOS_REWORK.md`, `docs/ANALISIS_REGLAS_NEGOCIO.md`, `docs/BITACORA_DESARROLLO.md`
- `docs/ACTOR_UX_UI.md` — Actor UX + Actor UI (puertas T-UX y T-UI, regla `20`)
- `docs/TEMA_VISUAL.md` — cuestionario de tema, ficha y galería (puerta T-TEMA, regla `23`)
- `docs/CONTRATO_DATOS.md` — contrato de datos (puerta T-DATOS, regla `21`)
- `docs/evidencias/REGISTRO.md` + `scripts/registro.ps1` — evidencia de la puerta DONE
- `docs/DIAGNOSTICO_POR_LOGS.md` — método y comandos de log por stack (regla `22`)
- `docs/PRUEBAS_AUTOMATIZABLES.md` + `scripts/auditar_ui.ps1` + `scripts/cobertura.ps1` — qué comprueba la máquina y qué la persona
- `docs/MODO_DEMO.md`, `docs/PILOTO_UN_DIA.md`, `docs/PUBLISH_APK.md`, `docs/OFFLINE.md`, `docs/ARQUITECTURA_OFFLINE.md`, `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`
- `docs/database/CAMINO_POR_STACK.md`, `CONECTAR_BD.md`, `STACK_DB.md`
- `docs/stitch/PANTALLAS_PARA_STITCH.md`, `COMO_USAR_EN_STITCH.md`
- `docs/EXPEDIENTE_TECNICO.md`, `docs/CI_CD.md`, `.gitlab-ci.yml.example`, `.github/workflows/ci.yml`
- `docs/DEUDA_CODIGO_GERMINACION.md` — roces del molde (no se actualiza solo; distinto de lecciones)
- `docs/LECCIONES_APRENDIDAS.md`, `docs/VERIFICACION.md`, `docs/SEGURIDAD.md`
- `.cursor/mcp.json.example` — MCP **Supabase** (sin Stitch)
- Plugin **GitHub y/o GitLab** en Cursor según el remoto del perfil
- `scripts/build_apk.ps1` — build release con claves públicas por `--dart-define` (ficha 2.20) · `scripts/upload_apk.ps1` — publicar el artefacto (regla `19`)
- `scripts/bitacora_totales.ps1` — suma y valida los minutos de `docs/BITACORA_DESARROLLO.md`
- `.cursor/rules/` (incl. `13` lecciones, `18` push+offline, `19` publicar APK, `20` Actor UX/UI, `21` contrato de datos, `22` logs primero, `23` tema visual)

