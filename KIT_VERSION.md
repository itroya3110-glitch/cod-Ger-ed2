# Versión de Código Germinación

**Versión actual: 2.25** — 2026-10-18

**Nombre del sistema:** Código Germinación

## Historial

| Versión | Fecha | Cambios principales |
|--------|-------|---------------------|
| 2.25 | 2026-10-18 | **Se retira el sistema de diseño forui + flex_color_scheme** (introducido en 2.22) por decisión del dueño: regla `23` y `TEMA_VISUAL.md` vuelven al tema propio (`ColorScheme` + un solo archivo de tema + galería); fuera la tabla de dueños, las plantillas por tipo de pantalla, el campo «Tipo de pantalla», el control de widgets Material sueltos en `auditar_ui.ps1` y la fila del perfil. Se mantiene la regla `.order()` del script y la ficha **4.40**, generalizada |
| 2.24 | 2026-10-15 | **Menos rework en publicación y bitácora (lecciones de un segundo proyecto)**: `upload_apk.ps1` ya no puede dar PASS con una config sin escribir (`PATCH` con `return=representation`, 0 filas = fallo con causa, relectura del `version_code`, lectura como `anon`, body UTF-8) · nuevo `scripts/build_apk.ps1` (claves públicas por `--dart-define`, rechaza `service_role`, exige keystore release) · nuevo `scripts/bitacora_totales.ps1` (suma/valida minutos, `-Actualizar`) · `auditar_ui.ps1` bloquea `.order('x')` sin `ascending` · fichas **1.17/1.18** (mapas, condicionales), **2.19** (config del update), **2.20** (dart-define), **3.35** (`.order`) · spec del update y `STACK_DB.md` con policies/`GRANT` de `app_config` · fila «Módulos de feature» en la bitácora · leyenda 👤: el dueño que **ejecuta y describe** la prueba cierra evidencia de dispositivo · los scripts con tildes (`auditar_ui`, `cobertura`, `upload_apk`) pasan a UTF-8 **con BOM**: en PowerShell 5.1 sin BOM las tildes salían rotas (fila de REGISTRO con «telÃ©fono») y los patrones `[oó]` no casaban bien |
| 2.23 | 2026-10-15 | **Lecciones de la bitácora de un alumno**: `upload_apk.ps1` verifica además MIME `application/vnd.android.package-archive`, tamaño y **SHA-256 del archivo descargado de la URL pública** (`-SinDescarga` opcional); `PUBLISH_APK.md` fija «el APK solo viaja por enlace HTTPS, nunca por mensajería» (ficha **2.17**) y nombre de archivo definitivo; ficha condicional **2.18** (App Links / `assetlinks.json` / `pm verify-app-links --re-verify`); **leyenda de evidencia** ✅/🧪/👤/⏳ en `REGISTRO.md` (simulación ≠ gesto real; declarado por el dueño ≠ observado) |
| 2.22 | 2026-10-04 | _(retirado en 2.25)_ **Sistema de diseño por defecto** en todo proyecto Flutter con UI: **forui** (dueño de cada widget, tema fuente de verdad) + **flex_color_scheme** (`ThemeData` Material derivado) sobre `material_ui`, verificados juntos en Flutter 3.47.2 (forui 0.27.4, flex 9.0.0, material_ui 1.5.0); tabla de dueño por widget, envoltorio `TablaApp`, **plantillas por tipo de pantalla** (lista, tabla, formulario, detalle, panel) y campo `Tipo de pantalla` en la ficha UI; `auditar_ui.ps1` bloquea `flutter/material.dart`, widgets Material sueltos, `showDialog` y `style:` por instancia (y arregla `.Count` con un solo archivo y el código de salida 0); `moon_flutter` descartada por no compilar con flex 9 (ficha **4.40**) |
| 2.21 | 2026-09-21 | **Arquitectura offline como principio**: `docs/ARQUITECTURA_OFFLINE.md` (un id del cliente, dos tablas locales caché+outbox, cache-first, upsert con merge, cuatro candados anti-duplicado, checklist fail-closed) — obligatoria cuando el perfil promete escritura sin red; enlazada desde regla `18`, `OFFLINE.md`, `CONTRATO_DATOS.md` §F y la tabla de lectura de `AGENTS.md`; tests A4 ampliados (mismo id = 1 fila, pull vacío no borra) y ficha **3.34** |
| 2.20 | 2026-09-17 | **El tema deja de improvisarse**: nueva puerta **T-TEMA** (`docs/TEMA_VISUAL.md` + regla `23`) con cuestionario por bloques (contexto real de uso, marca, color, tipografía, forma/densidad, componentes, **movimiento/animación**, iconografía, accesibilidad, claro/oscuro), ficha de tokens, **galería de componentes** como evidencia en el dispositivo, `C14`/`C15` en Clarify, control **6b** de la puerta DONE y detección de color/tamaño/radio cableado en `scripts/auditar_ui.ps1` |
| 2.19 | 2026-09-17 | **Nube directa, E2E al final y manuales con capturas reales**: fuera emulador/stack local — rutas de datos reducidas a **D1 Firebase nube · D2 Supabase nube · D3 hosting web** con entorno de **dev** separado de prod y recomendación del agente; **T-E2E** (Patrol) pasa a ser el **último paso** con evidencia (Fase 4E) y retirada de Patrol + release final; `docs/manual/MANUAL_POR_ROL.md` + ficha **4.39**: las capturas del manual salen de Patrol, no de golden tests |
| 2.18 | 2026-09-17 | **Proyecto completo con evidencia por función**: control **2b** de la puerta DONE (cobertura de dominio ≥ umbral y 0 archivos sin test) + `scripts/cobertura.ps1` (mide solo dominio, lista líneas sin cubrir, escribe fila en REGISTRO) + job de cobertura en ambas CI + `C13` en el perfil (ritmo y umbral) + tabla de **minutos por bloque** en la bitácora |
| 2.17 | 2026-09-16 | **Diagnóstico y verificación**: regla `22-logs-primero` (ante un error, log antes que código) + `docs/DIAGNOSTICO_POR_LOGS.md` + ficha **4.38**; cierre de K-14 con `docs/PRUEBAS_AUTOMATIZABLES.md` (tests A1–A6, auditoría por script, cajón irreducible) y `scripts/auditar_ui.ps1` |
| 2.16 | 2026-09-16 | **Molde completo y sin duplicar**: andamiaje restaurado (WORKFLOW, PROJECT_PROFILE, EXPEDIENTE, REGISTRO, CI/CD, database, stitch, specs, reglas `00`/`05`/`07`/`09`/`12`/`17`); **puerta DONE canónica solo en `RECETA_MENOS_REWORK.md`**; evidencia automática con `scripts/registro.ps1`; `T-UX` partido en **T-UX** (antes de Plan) + **T-UI** (antes de maquetar); nueva puerta **T-DATOS** (`CONTRATO_DATOS.md`, regla `21`); regla `19` pasa a publicar **por rebanada o a petición** (no por tarea); límites de tamaño de tarea/módulo/Converge |
| 2.15 | 2026-09-16 | **Actor UX + Actor UI** como puerta previa a la UI: `docs/ACTOR_UX_UI.md`, tarea `T-UX`, regla `20-actor-ux-ui` (modos ≠ roles, ficha por pantalla con `Cómo se llega`, matriz `puedeAbrir`, estados 1:1, sin demos en producción) |
| 2.14 | 2026-09-16 | `LECCIONES_APRENDIDAS.md` (fichas 1.1–4.37 + checklist §5); reglas `13` y `19` (publicar APK mismo turno); push: Function+token+IAM; offline: anti-wipe / un kick cabecera+líneas |
| 2.13 | 2026-09-14 | Puertas obligatorias **Push FCM bidireccional** + **humo offline en dispositivo**; DONE fail-closed sin evidencia (REGISTRO PASS o N/A+motivo). T-PUSH / T-OFFLINE; specs `MODULO_NOTIFICACIONES_PUSH.md` + `OFFLINE.md`; regla `18-push-offline`; cierra K-07 |
| 2.12 | 2026-09-02 | Auto-update: `versionCode` + SHA-256; CI en **GitHub Actions o GitLab CI** (marcar en perfil); plantilla `publish_apk` (cierra K-06); Stitch HTML manual / inventario MD; `.env` Flutter; `AUDITORIA_NAVEGACION`; modo demo (1–8 + T01–T07); DONE fail-closed sin REGISTRO; receta piloto un día (K-01 abierto) |
| 2.11 | 2026-08-29 | `CG.challenge`: Analista Crítico de reglas/casos límite; `ANALISIS_REGLAS_NEGOCIO.md`; expediente §6.1; puerta Specify→Plan |
| 2.10 | 2026-08-11 | CI: format + analyze + test en MR/default; build solo en default; rules/RLS fuera del YAML base |
| 2.9 | 2026-08-11 | Orden canónico unificado; local≠producto; DONE por dispositivo; regla `07-stitch-md-*` |
| 2.8 | 2026-08-11 | Receta menos rework + puerta DONE |
| 2.7 | 2026-08-11 | Clarify, TASKS, Converge, frases `CG.*` |
| 2.6 | 2026-08-06 | Renombre oficial: **Código Germinación** |
| 2.5 | 2026-07-29 | Lecciones ampliadas |
| 2.4 | 2026-07-25 | Expediente siempre; CI GitLab; CD opcional |
| 2.3 | 2026-07-25 | Plataforma + nube/local; auto-update |
| 2.2 | 2026-07-25 | Stitch MD + HTML manual; APK + teléfono |
| 2.1 | 2026-07-25 | MD-first; caminos Firebase/Supabase |
| 2.0 | 2026-07-12 | V1–V4/D1–D5; rebanada; CI |
| 1.x | 2026-07 | Base + Stitch MCP |

## Al actualizar

1. Sube la versión aquí.
2. Recomprime y redistribuye (`PARA_EL_PROFESOR.md`).

