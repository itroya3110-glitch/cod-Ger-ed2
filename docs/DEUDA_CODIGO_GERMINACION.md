# Deuda y roces conocidos de Código Germinación

Documento de **mantenimiento de Código Germinación** (no de una app de cliente).

| Tipo | Dónde va | Cuándo se actualiza |
|---|---|---|
| Error/patrón de **un proyecto** (generalizado) | `docs/LECCIONES_APRENDIDAS.md` | Al cerrar el proyecto o al repetir el síntoma (regla `13`) — **no es automático** |
| Roce / deuda / limpieza de **Código Germinación** | **Este archivo** | Cuando se detecte o se cierre un ítem al editar Código Germinación |
| Progreso de un proyecto concreto | `CHECKLIST.md` + `BITACORA_DESARROLLO.md` | Cada sesión |

Las lecciones **no se rellenan solas**. El asistente (o el profesor) debe volcar el patrón.  
Este archivo evita mezclar "arreglar el molde" con "lección de una app".

**Versión de Código Germinación al último repaso:** 2.25 (2026-10-18)

---

## Cómo usar

1. Al rozar con Código Germinación en un proyecto real → añadir fila aquí (si es del molde) **y/o** ficha en lecciones (si es patrón de app).
2. Al redistribuir una versión nueva → revisar ítems `abierto` y subir `KIT_VERSION.md` si se cerraron varios.
3. No borrar historial: marcar `cerrado` con versión/fecha.

---

## Roces abiertos (post 2.4)

| ID | Roce | Impacto | Qué hacer | Estado |
|---|---|---|---|---|
| K-01 | Validar Código Germinación en **una demo real** de un día (APK + remoto GitHub o GitLab + expediente demo) | Alto — mide velocidad/cobro de verdad | Correr un proyecto piloto (`docs/PILOTO_UN_DIA.md` + `docs/MODO_DEMO.md`); anotar **tiempos reales** en bitácora; cerrar o abrir ítems según roce. **Sigue abierto en 2.12** (GitHub+GitLab y modo demo plantillados; falta el piloto) | abierto |
| K-02 | Plugin GitHub **o** GitLab en Cursor requiere auth; runners/imagen de los examples pueden no coincidir con el grupo | Medio — CI no arranca "de fábrica" | Documentar en el piloto: remoto elegido, imagen real, tags de runner, variables; ajustar el example. **Sigue abierto en 2.12** (el molde ya admite GitHub Actions y GitLab CI) | abierto |

| K-17 | `scripts/cobertura.ps1` está validado con un `lcov.info` sintético, no contra un `flutter test --coverage` real; el umbral 90% y las rutas de dominio por defecto están sin calibrar, y el job de cobertura de GitLab exige `pwsh` en la imagen | Medio — el control 2b puede dar falso rojo el primer día | En el primer proyecto completo: correr el script tras un `flutter test --coverage` real, fijar rutas y umbral en `PROJECT_PROFILE` (C13) y anotar los minutos en la bitácora. Si la imagen de CI no trae `pwsh`, dejar la cobertura en local antes de Converge | abierto |
| K-23 | `build_apk.ps1` está probado solo con `-DryRun` y rutas de aborto (sin compilar un proyecto Flutter real), y la comprobación de lectura `anon` y el `PATCH` con `return=representation` de `upload_apk.ps1` no se han ejecutado contra un Supabase real; la CI sigue construyendo con `flutter build apk` plano (solo comprueba que compila) | Medio — falso rojo o hueco el primer publish real | En el primer publish con Supabase: correr `build_apk.ps1` completo, `upload_apk.ps1` y ver que pasan; ajustar mensajes. Si la CI llega a distribuir su APK, cambiar su job a `build_apk.ps1` | abierto |
| K-22 | La verificación nueva de `upload_apk.ps1` (MIME, tamaño, hash descargado) está validada solo por sintaxis y `-DryRun`, no contra un Storage real de Firebase/Supabase; algunos Storage pueden devolver otro `Content-Type` o `Content-Length` con compresión | Bajo — falso rojo el primer publish | En el primer publish real: confirmar que pasa; si el MIME difiere, corregir el `Content-Type` de la subida, no relajar el control | abierto |

---

## Cerrados (historial de Código Germinación)

| ID | Roce | Cerrado en | Nota |
|---|---|---|---|
| K-21 | Sistema de diseño por defecto forui + flex_color_scheme (versión 2.22): el dueño lo evaluó y **no servía para su forma de desarrollar** | **2.25** | Retirado entero: regla `23`, `TEMA_VISUAL.md` (vuelve al `ColorScheme` + tema propio en un solo archivo), perfil, `AGENTS.md`, checklist, `auditar_ui.ps1` (sin control de widgets Material ni `-SinSistemaDeDiseno`) y campo «Tipo de pantalla» de la ficha UI. Se conserva la ficha **4.40**, generalizada a cualquier paquete de UI de terceros |
| K-20 | El kit tenía la **puerta** de offline (`OFFLINE.md`, qué probar) pero no el **patrón de construcción**: cada proyecto reinventaba el almacén local y reaparecían duplicados y catálogos vaciados (fichas 3.27/3.28/3.30 se parcheaban sueltas) | **2.21** | `docs/ARQUITECTURA_OFFLINE.md` fija el patrón único (id del cliente, caché+outbox, cache-first, merge, 4 candados); enlazado en regla `18`, `OFFLINE.md`, `CONTRATO_DATOS.md` §F, `AGENTS.md`; tests A4 ampliados; ficha raíz **3.34** |
| K-19 | El kit decía "tema base antes de pantallas" pero **nunca preguntaba cómo debía ser ese tema**: color, tipografía, densidad, forma y animación se decidían al maquetar la primera pantalla, y cambiarlos después obligaba a repasar todas | **2.20** | `docs/TEMA_VISUAL.md` (cuestionario §A–§J + ficha de tokens + galería de componentes) + regla `23` + tarea `T-TEMA` entre T-DATOS y T-UI + `C14`/`C15` en Clarify + control **6b** en la puerta DONE + `auditar_ui.ps1` bloquea color/tamaño/radio cableado fuera del archivo de tema |
| K-18 | El molde asumía emulador/stack local para datos y dejaba E2E como "opcional, nunca puerta": las rules y la latencia reales aparecían tarde, y el manual por rol no decía de dónde salían las capturas | **2.19** | Rutas reducidas a **D1/D2/D3 siempre en la nube** con entorno de dev separado de prod (`CAMINO_POR_STACK.md`, `CONECTAR_BD.md`, `STACK_DB.md`); **T-E2E** como último paso con evidencia (Fase 4E en CHECKLIST/WORKFLOW, fila en TASKS y VERIFICACION) y retirada de Patrol antes del release final; `docs/manual/MANUAL_POR_ROL.md` + ficha **4.39** fijan Patrol (no golden) como fuente de capturas |
| K-16 | El kit solo exigía tests del **núcleo** (A1–A6) y prohibía "un test por función": en proyecto completo eso dejaba reglas de negocio enteras sin probar y sin forma de saber cuáles | **2.18** | Control **2b** de la puerta DONE (cobertura de dominio ≥ umbral, 0 archivos al 0%); `scripts/cobertura.ps1` mide solo dominio y lista las líneas sin cubrir; `C13` fija ritmo, rutas y umbral; job de cobertura en ambas CI; criterio explícito de qué es función de dominio y qué es fontanería |
| K-15 | El molde no decía cómo se diagnostica: se editaba código antes de leer el log, y el método de **4.37** (logs e IAM primero) vivía solo en una ficha de push | **2.17** | Regla `22-logs-primero` (alwaysApply); `docs/DIAGNOSTICO_POR_LOGS.md` con método y comandos por capa; ficha **4.38**; bloque propio en el checklist preventivo |
| K-14 | La verificación de producto era casi toda **manual** (smoke, push, offline, update): el script escribía la fila, no observaba nada | **2.17** | `docs/PRUEBAS_AUTOMATIZABLES.md` reparte los controles en tres cajones (tests A1–A6 / auditoría por script / irreducible); `scripts/auditar_ui.ps1`; controles 2 y 6 de la puerta DONE con contenido definido. Queda en C solo lo que ningún test puede afirmar con honestidad |
| K-13 | Publicar el APK **tras cada tarea** costaba ~15 min por tarea (**2.7**) sin que nadie probara esas versiones intermedias | **2.16** | Regla `19` reescrita: se publica al cerrar rebanada/módulo o al anunciar prueba, agrupando el turno en un publish; sigue fail-closed para "listo para probar" |
| K-12 | No existía artefacto ni puerta para el **contrato de datos**, aunque la lección **4.6** ya decía "modelo + repo + provider antes de maquetar": se reescribían pantallas al llegar el dato real | **2.16** | `CONTRATO_DATOS.md`; tarea `T-DATOS`; regla `21-contrato-de-datos`; puertas en RECETA (control 5), CHECKLIST 2D/2V, VERIFICACION y TASKS |
| K-11 | La puerta DONE estaba copiada en RECETA, TASKS, CHECKLIST, VERIFICACION y AGENTS: cada cambio exigía 5–6 ediciones y nacían contradicciones (misma causa que K-03) | **2.16** | Tabla canónica **solo** en `RECETA_MENOS_REWORK.md` §Puerta DONE; el resto la referencia en una línea |
| K-10 | El molde citaba ~20 documentos y 7 reglas inexistentes (incl. `docs/evidencias/REGISTRO.md`, de la que depende el DONE): el agente perdía turnos en rutas muertas o improvisaba el contenido | **2.16** | Andamiaje creado: WORKFLOW, PROJECT_PROFILE, EXPEDIENTE, ANALISIS_REGLAS_NEGOCIO, BITACORA, CI_CD, SEGURIDAD, PILOTO, PUBLISH_APK, AUDITORIA_VISUAL/NAVEGACION, `database/`, `stitch/`, `specs/`, REGISTRO + `scripts/registro.ps1`, reglas `00`/`05`/`07`/`09`/`12`/`17`/`21` |
| K-09 | No había método de producto antes de la UI: roles/modos, flujos por rol y visibilidad se improvisaban al maquetar (pantallas huérfanas, acciones prohibidas visibles, estados con copy distinto por app) | **2.15** | `ACTOR_UX_UI.md`; tarea `T-UX`; regla `20-actor-ux-ui`; puertas en CHECKLIST 1/2V/4, RECETA, VERIFICACION y MODO_DEMO |
| K-08 | El molde no tenía memoria de errores (lecciones) ni extraía anti-patrones de push/offline/APK a reglas operativas | **2.14** | `LECCIONES_APRENDIDAS.md`; reglas `13` y `19`; Function+IAM en spec push; anti-wipe en `OFFLINE.md` |
| K-07 | Push FCM bidireccional + humo offline no eran puertas DONE; se podía “cerrar” APK/dual-app con notificaciones/offline a medias | **2.13** | T-PUSH + T-OFFLINE; RECETA/CHECKLIST/VERIFICACION/MODO_DEMO; specs push + `OFFLINE.md`; regla `18-push-offline`; DONE fail-closed sin evidencia |
| K-06 | CD (publicar APK a Storage tras CI) no estaba plantillado, solo descrito | **2.12** | Job `publish_apk` GitLab `when: manual` (comentado) + stub GitHub `workflow_dispatch`; `docs/PUBLISH_APK.md` → `scripts/upload_apk.ps1` |
| K-03 | local-first vs prueba producto | **2.9** | Local = schema/rules; producto = dispositivo del perfil (`RECETA`, WORKFLOW 2D, CHECKLIST) |
| K-04 | Nombre regla `07-stitch-mcp-*` | **2.9** | Renombrada a `07-stitch-md-implementacion.mdc` |
| K-05 | `CONECTAR_STITCH_MCP.md` confuso | **2.9** | Stub de 1 pantalla → `COMO_USAR_EN_STITCH.md` |
| — | Orden CI / seed / DONE / APK universal / tests "si existen" | **2.9** | Orden canónico unificado; DONE por plataforma; tests núcleo en T05/T06 |
| — | Stitch MCP / ID de proyecto como puerta | 2.2 | MD-first + HTML manual al final |
| — | CI opcional en demo vs CI siempre | 2.4 | CI siempre en el remoto del perfil; ritmo solo profundiza docs |
| — | Chrome / AVD / Telefono_2 como entorno estándar | 2.2 | Teléfono + APK + auto-update (Android) |
| — | Expediente opcional / ambiguo en demo | 2.4 / **2.12** | Siempre; demo 1–8 (9–16 N/A con motivo) / completo 1–20 |
| — | Auto-update "opcional" con APK directo | 2.3 | Obligatorio si hay canal APK |

---

## Relación con lecciones aprendidas

- Si en el piloto falla **runner / imagen / plugin** del remoto elegido → cerrar o afinar **K-02** aquí; si el patrón es "CI Flutter mal tipada", además ficha `[General]`/`[Flutter]` en lecciones.
- **No** duplicar párrafos largos en ambos sitios: Código Germinación se arregla aquí; el hábito del desarrollador va a lecciones.

---

## Checklist al cerrar un roce

- [ ] Ítem marcado `cerrado` con versión  
- [ ] Archivos de Código Germinación actualizados (sin dejar la contradicción)  
- [ ] `KIT_VERSION.md` subido si el cambio se redistribuye  
- [ ] Si aplica: 1 línea en historial de `KIT_VERSION.md`  

