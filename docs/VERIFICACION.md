# Comandos de verificación

Mismos comandos en local y en la CI del **remoto del perfil** (GitHub Actions o GitLab CI).  
Orden y puerta DONE: `docs/RECETA_MENOS_REWORK.md`.  
Política de jobs: `docs/CI_CD.md` (format + analyze + test en PR/MR y default; build arm64 solo en default).

Completar según stack del `PROJECT_PROFILE` (ejemplo Flutter abajo).

| Control | Comando exacto | Resultado esperado | Aplica |
|---|---|---|---|
| Formato | `dart format --set-exit-if-changed .` | exit 0 | **sí** (Flutter) — job CI en PR/MR + default |
| Lint/análisis | `flutter analyze` _(u equiv.)_ | exit 0 | **sí** — PR/MR + default |
| Tests del núcleo | `flutter test` _(crear en T05/T06; cuáles: `docs/PRUEBAS_AUTOMATIZABLES.md` A1–A6)_ | exit 0 | **sí** desde rebanada — PR/MR + default |
| Cobertura de dominio | `.\scripts\cobertura.ps1 -Umbral <perfil> -Rutas <carpetas de dominio>` — toda función que decide/calcula/valida/transforma sale con test | exit 0: ≥ umbral y 0 archivos de dominio al 0% | **proyecto completo** — PR/MR + default; en demo, informativa |
| Build artefacto | `flutter build apk --release --target-platform android-arm64` / `build web` / otro. **Para publicar** (APK al dueño): `scripts/build_apk.ps1` (inyecta claves públicas por `--dart-define`; ficha **2.20**) | artefacto arm64 (o split-per-abi conservando arm64) | **sí** — CI solo en rama default; local cuando haga falta |
| Rules / RLS | contra el proyecto de **dev** de la nube: caso + y caso − por rol (sin emulador ni stack local) | `permission-denied` en el caso −; OK en el + | **Fase 2D**; job CI opcional (no en YAML base) |
| Publicar update | `scripts/upload_apk.ps1` → Storage + `version_code` + `sha256` + `apk_url` (regla `19`, `docs/PUBLISH_APK.md`) | teléfono detecta `versionCode`; HEAD 200 + MIME + hash descargado; config releída (y legible como `anon` en Supabase, ficha **2.19**); update probado en un **2.º** dispositivo | solo APK directo; al cerrar rebanada o al anunciar prueba |
| Pre-flight Firebase | `projects:list` + apps + DB | OK | sí/no |
| Pre-flight Supabase | link/MCP + migraciones | OK | sí/no |
| Seed día 1 | script/SQL documentado | roles de prueba listos | sí si hay BD |
| Contrato de datos (T-DATOS) | Checklist §G de `CONTRATO_DATOS.md`: campos, estados con copy por app, permisos con caso negativo, repo+proveedor | §G completo antes de maquetar | **sí** si hay UI con datos |
| Tema visual (T-TEMA) | Ficha de `TEMA_VISUAL.md` completa + **galería de componentes** abierta en el dispositivo del perfil (claro y oscuro si aplica, con texto agrandado del sistema) | ficha sin pendientes; galería aprobada por el dueño; contraste AA; ningún estado solo por color | **sí** si hay UI — antes de maquetar |
| Visibilidad por rol | Recorrer la app con cada rol: nav real vs matriz `puedeAbrir` (`ACTOR_UX_UI.md` §F) | sin pantalla huérfana ni acción prohibida visible | **sí** si hay roles |
| UI limpia (producción) | `.\scripts\auditar_ui.ps1` — acciones vacías, `catch` vacío, placeholders, datos de ejemplo, rutas huérfanas | 0 bloqueantes (exit 0) | **sí** si hay UI |
| Smoke producto | 1 acción DoD en **dispositivo del perfil** | visible / OK | **sí** |
| Smoke cloud | 1 escritura desde dispositivo → consola | documento visible | sí si nube |
| Push bidireccional (T-PUSH) | Matriz en `MODULO_NOTIFICACIONES_PUSH.md` en **teléfonos físicos** (cliente↔ops, foreground+background) | PASS en REGISTRO | **sí** si dual-app/APK; si no, N/A+motivo |
| Push: logs + IAM Function | `gcloud functions logs read <fn> --gen2` (o equiv.); SA con `roles/datastore.user` + `roles/firebasecloudmessaging.admin` | sin `PERMISSION_DENIED` en logs; aviso llega | **sí** si FCM/Functions; si “no llega nada”, hacer **antes** de tocar el cliente |
| Humo offline (T-OFFLINE) | Matriz en `OFFLINE.md`: sin red → cola/acción → online → sync; UI sin éxito falso; cabecera+líneas juntas; pull vacío no borra | PASS en REGISTRO | **sí** si dual-app/APK; si no, N/A+motivo |
| E2E `T-E2E` (último paso) | `patrol test` contra **dev/staging con seed** (jamás prod), tras respaldo verificado | recorridos verdes por rol + capturas en `docs/manual/capturas/<rol>/`; después, Patrol retirado y release final publicado | **sí, al cerrar el proyecto**; `N/A` + motivo si el dueño renuncia |
| Secretos | escaneo / revisión | sin secretos en repo | sí |

## Qué comprueba una máquina y qué comprueba una persona

Reparto completo en `docs/PRUEBAS_AUTOMATIZABLES.md`: tests baratos (A1–A6), auditoría por script (`auditar_ui.ps1`, `upload_apk.ps1`) y lo irreducible (push real en background, update en un 2.º teléfono, percepción visual, aceptación del dueño). Un control que puede pasar de manual a test, se pasa; el que no, se ejecuta y se registra con `-Manual`.

## Ante un fallo

Antes de tocar código: **leer el log** (regla `22`, `docs/DIAGNOSTICO_POR_LOGS.md`). El arreglo se verifica repitiendo el comando que falló, no uno parecido.

## Dispositivo de prueba

1. Android APK → teléfono físico (+ auto-update). **No** Chrome/AVD como estándar.
2. Web → navegador del perfil.
3. Desktop → build nativo.
4. Copiar artefacto a la ruta de entrega del perfil cuando aplique.

## Evidencia

Cada PASS en `docs/evidencias/REGISTRO.md`: fase, comando, resultado, entorno, commit/artefacto, URL pipeline si aplica. **Sin esa fila no hay DONE.**

La fila no se escribe a mano: `scripts/registro.ps1 -Tarea "T05" -Comando "flutter test"` ejecuta, captura el código de salida y el commit, y la inserta. Pasos observados (smoke, push, offline, update) van con `-Manual "<qué se observó>" -Resultado PASS`.

**Push + offline (fail closed):** en productos Android APK o par cliente+ops, T-PUSH y T-OFFLINE exigen fila PASS (o `N/A` + motivo explícito, p. ej. web-only). Sin evidencia **no** marcar DONE / “proceso listo”.

