# Checklist del proyecto

Marca `[x]` solo con evidencia observada en `docs/evidencias/REGISTRO.md` (se escribe con `scripts/registro.ps1`). Usa `N/A — motivo` cuando una ruta no aplique.

> Puerta DONE y límites de tamaño: `docs/RECETA_MENOS_REWORK.md` (fuente única). Aquí solo se marcan fases.

**Proyecto:** _(pendiente)_  
**Fase actual:** 0 — Preparación

## Fase 0 — Preparación reproducible

- [ ] Código Germinación copiado y proyecto abierto.
- [ ] Git inicializado y primer commit creado.
- [ ] `.gitignore` revisado antes del primer commit.
- [ ] `.env` creado solo si hace falta; secretos fuera del repo y del chat.
- [ ] Versiones de SDK/runtime registradas.
- [ ] `docs/evidencias/REGISTRO.md` disponible y `scripts/registro.ps1` probado una vez.

**Puerta:** repositorio recuperable y sin secretos detectados.

## Fase 1 — Descubrimiento (Clarify + Specify)

- [ ] **Clarify** cerrado en `PROJECT_PROFILE.md` (flujo crítico, roles, offline/pagos, ritmo, hecho día 1, fuera de alcance).
- [ ] Problema, usuario y resultado de negocio definidos.
- [ ] Flujo crítico de valor definido.
- [ ] Roles y matriz preliminar de permisos.
- [ ] Alcance incluido, excluido y criterio de éxito.
- [ ] **Plataforma(s)** definidas (Android / iOS / Web / Windows / macOS / Linux / otra).
- [ ] **Ruta de datos elegida entre las tres del kit** (D1 Firebase nube · D2 Supabase nube · D3 hosting web): el agente **recomienda una** con motivo, el dueño decide. Sin emulador ni stack local (`CAMINO_POR_STACK.md`).
- [ ] Ritmo: demo rápido o proyecto completo (CI siempre en GitHub Actions **o** GitLab CI). Demo: `docs/MODO_DEMO.md`.
- [ ] Conectividad, accesibilidad e integraciones.
- [ ] Datos personales/sensibles identificados.
- [ ] Supuestos numerados, reversibles y riesgos principales.
- [ ] **Specify:** Given/When/Then del flujo crítico (3–8) en expediente, con al menos un caso “no puede”.
- [ ] **CG.challenge:** reglas del flujo crítico cuestionadas → expediente §6.1 (o N/A — sin restricciones rol/estado). Ver `ANALISIS_REGLAS_NEGOCIO.md`.

- [ ] **T-UX — Actor UX** (`docs/ACTOR_UX_UI.md` §§B–D): inventario de roles (modos marcados **no rol**), ficha UX por rol (Yo soy · Quiero · Miedo · Flujo · No ve · Terminé cuando), síntesis priorizada.
- [ ] Cada paso del flujo UX tiene G/W/T o `smoke` (sin pasos huérfanos).

**Puerta:** Clarify OK + G/W/T + challenge (o N/A) + **T-UX** cerrado; listo para Plan.

## Fase 2 — Plan (perfil, expediente, TASKS)

- [ ] `docs/PROJECT_PROFILE.md`: constitution + decisiones + rutas V1–V4 / D1–D3.
- [ ] **Decisiones cerradas** + ritmo; `CAMINO_POR_STACK.md` leído y ruta de datos confirmada por el dueño.
- [ ] `docs/TASKS.md` con T01… (demo T01–T07) y rebanada = primeras T.
- [ ] `BITACORA_DESARROLLO.md` lista (tiempos por sesión para cobro).
- [ ] Stack elegido por necesidad, costo, experiencia y operación.
- [ ] `docs/EXPEDIENTE_TECNICO.md` **siempre**: demo §§1–8 (9–16 N/A + motivo); completo §§1–20 + specs por módulo.
- [ ] Specs `docs/specs/` **solo** si proyecto completo; en demo, G/W/T viven en el expediente (no exigir specs sueltos).
- [ ] Navegación/contratos y estructura de carpetas documentados.
- [ ] Primera rebanada vertical = tareas concretas en `TASKS.md`.
- [ ] Repo **GitHub o GitLab** identificado (URL y elección en perfil/expediente).
- [ ] `docs/SEGURIDAD.md` revisado y riesgos registrados.
- [ ] `docs/VERIFICACION.md` con comandos exactos (= jobs del remoto).
- [ ] ADR para decisiones costosas o difíciles de revertir.

**Puerta:** Plan listo; siguiente acción = `CG.implement` sobre la primera `TODO`.

## Fase 2V — Diseño visual (condicional)

- [ ] **T-DATOS cerrado** antes de esta fase (`docs/CONTRATO_DATOS.md` §G): sin contrato no hay ficha UI que valga.
- [ ] **T-TEMA — tema visual** (`docs/TEMA_VISUAL.md`, regla `23`): §A contexto real de uso + §B identidad respondidos; ficha de tema completa (semilla, claro/oscuro, colores de estado 1:1 con el contrato, tipografía, radio base, escala de espaciado, densidad, zona tocable, navegación, movimiento); tema en **un solo archivo**; **galería de componentes vista en el dispositivo del perfil y aprobada por el dueño**. Sin esto no se maqueta.
- [ ] **T-UI — Actor UI** (`docs/ACTOR_UX_UI.md` §E): principios (densidad y forma **tomadas de la ficha de tema**, un primario, estados, **copy de estados 1:1** entre apps) + **una ficha UI por pantalla del flujo UX** con `Cómo se llega`.
- [ ] **Matriz `puedeAbrir`** (§F) completa y coherente con el “No ve” de cada rol; lo no permitido se **oculta**.
- [ ] Checklist §G marcado (sin demos/seeds en UI de producción; sin jerga ops en cliente; destructivos con confirmación).
- [ ] V1: `PANTALLAS_PARA_STITCH.md` generado (texto pegable); implementar desde el MD; o
- [ ] V1 (solo al **final** del visual): HTML manual en `export/screens/` si se adopta diseño Stitch; o
- [ ] V2 externo / V3 tokens / V4 N/A.
- [ ] Fuente visual: MD / HTML adoptado / design / tokens.
- [ ] Dispositivo de prueba anotado en perfil/TASKS (APK+teléfono solo si Android; no exigir aquí el APK).

**Puerta:** `T-DATOS` + `T-TEMA` + `T-UI` cerrados (contrato + tema con galería aprobada + ficha por pantalla + `puedeAbrir`) — reglas `21`, `23` y `20`; ninguna pantalla se maqueta sin las tres. En V1 la fuente es el MD. Sin MCP/ID Stitch. HTML no bloquea el inicio. (APK/auto-update = Fase 3 si aplica.)

## Fase 2D — Datos (dev en la nube = schema/rules; producto = dispositivo)

- [ ] **T-DATOS — contrato de datos** (`docs/CONTRATO_DATOS.md`): entidades del flujo, campos con tipo/obligatoriedad/validación, estados con copy por app, permisos por rol con un caso negativo, repositorio + proveedor por entidad, comportamiento offline (o N/A+motivo). Checklist §G marcado.
- [ ] `docs/database/STACK_DB.md` completo con entornos y servicios necesarios.
- [ ] **Entorno de dev en la nube separado de producción** (proyecto `-dev`, branch o base/dominio distintos) e identificadores anotados en `STACK_DB.md`. **Sin emulador ni stack local.**
- [ ] **Pre-flight de la ruta** (`CONECTAR_BD.md`) ejecutado contra ese entorno de dev — CLI/sesión OK, proyecto seleccionado verificado antes de escribir.
- [ ] Migraciones versionadas y reversibilidad evaluada.
- [ ] Seed sintético reproducible (**día 1**): usuarios/roles de prueba listos.
- [ ] RLS/Security Rules/autorización implementadas.
- [ ] Pruebas positivas y negativas de permisos pasan **contra dev/staging** (la negativa es la que vale: el rol que no debe poder, no puede).
- [ ] Tras rules/RLS OK en dev → **1 smoke cloud** desde el **dispositivo del perfil** contra dev/staging (sin `catch` vacío).
- [ ] Lint/pruebas de BD pasan.
- [ ] Producción existe como entorno aparte y **nadie escribe en ella** durante el desarrollo.
- [ ] Credenciales privilegiadas ausentes del cliente.

**Puerta:** contrato de datos cerrado + schema/permisos OK en dev/staging + smoke de producto en el dispositivo del perfil.

## Fase 3 — Primera rebanada vertical

Orden: T01 scaffold → T02 CI → T03/T04 seed+smoke → T05 auth+tests → T06 flujo → T07 auto-update si APK.

- [ ] Scaffold y estructura real del stack.
- [ ] Tema base implementado desde la ficha de `TEMA_VISUAL.md` (no improvisado en la primera pantalla).
- [ ] **CI del remoto** (T02): format + analyze + test verdes (PR/MR y default); build **arm64** verde en default — ver `CI_CD.md`.
- [ ] Flujo crítico UI/API → auth → autorización → dato (**sin mocks permanentes**).
- [ ] Given/When/Then cubiertos; **tests del núcleo creados** (auth/permisos/validaciones).
- [ ] **Proyecto completo:** `.\scripts\cobertura.ps1` exit 0 — toda función de dominio de la rebanada con test (control 2b). En demo: `N/A — ritmo demo`.
- [ ] Smoke en **dispositivo del perfil** (Android → APK + teléfono; web → navegador; etc.).
- [ ] **Auto-update** si Android APK directo; si no, N/A — motivo. Publicar al **cerrar la rebanada** o al anunciar prueba (regla `19`; no dejar el APK solo en `build/`).
- [ ] **T-PUSH (obligatorio si dual-app / Android APK):** FCM (o equiv.) bidireccional en dispositivos físicos; Function + tokens (tema solo fallback); IAM de la SA (`datastore.user` + `firebasecloudmessaging.admin`) verificado si “no llega nada”; PASS en REGISTRO. `N/A` solo con motivo (p. ej. web-only / sin par cliente+ops).
- [ ] **T-OFFLINE (obligatorio si dual-app / Android APK):** humo offline (crear/encolar/acción sin red + sync + UI honesta); cabecera+líneas en un kick; pull vacío **no** borra; PASS en REGISTRO. `N/A` solo con motivo.
- [ ] URL pipeline + PASS en `REGISTRO.md`.

**Puerta:** flujo real en dispositivo del perfil + analyze/test/build verdes + REGISTRO + **push/offline PASS o N/A+motivo** (fail closed).

## Fase 4 — Implementación por módulo (Tasks → Implement → Converge)

### Módulo: __________

- [ ] Spec / criterio de la tarea `TASKS.md` leídos.
- [ ] Criterios de aceptación y matriz rol × acción cubiertos.
- [ ] **Una sola** tarea atómica `TODO` a la vez (`CG.implement`).
- [ ] Validación, errores, loading, vacío, offline y concurrencia tratados según aplique.
- [ ] Tareas pesadas no bloquean la UI.
- [ ] Tests del núcleo actualizados si la tarea tocó dominio (obligatorios desde rebanada).
- [ ] **Puerta DONE completa** según `docs/RECETA_MENOS_REWORK.md` §Puerta DONE (controles 1–9). Sin fila PASS en REGISTRO no hay `DONE`.
- [ ] Build verde y pipeline del remoto verde.
- [ ] **Converge** OK (`CG.converge`); error típico de sesión → bitácora (+ ficha lecciones si es patrón nuevo).
- [ ] Documentación y evidencia actualizadas.

### Pantalla: __________ (si aplica)

- [ ] Inventario funcional y visual 1:1 contra la fuente elegida (MD por defecto), **contra su ficha UI** (`ACTOR_UX_UI.md` §E1) y **contra el contrato de datos** (`CONTRATO_DATOS.md`).
- [ ] Un solo primario; vacío/carga/error honestos; destructivos con confirmación; copy de estados igual que en la otra app.
- [ ] Visibilidad = matriz `puedeAbrir`: el rol llega por una entrada visible y no ve lo prohibido.
- [ ] `.\scripts\auditar_ui.ps1` sin bloqueantes (cajón B de `docs/PRUEBAS_AUTOMATIZABLES.md`).
- [ ] Navegación, estados, permisos y acciones depurados.
- [ ] Captura comparada y diferencias corregidas, o auditoría estándar V3.
- [ ] Accesibilidad básica: contraste, tamaño, foco/teclado y lectores según plataforma.
- [ ] Registrada en `docs/AUDITORIA_VISUAL.md` y checkpoint Git.

**Puerta:** no avanzar si fallan build, criterios o CI del remoto.

## Fase 4E — T-E2E con Patrol (último paso técnico)

Se abre **solo** cuando todos los módulos están en Converge y las pantallas ya no se van a mover. Antes de eso, montar E2E es reescribir recorridos (`RECETA_MENOS_REWORK.md` §T-E2E).

- [ ] Entorno: **dev/staging con seed sintético**. Jamás producción (**3.29**) — si el único entorno disponible es prod, se aborta.
- [ ] **Respaldo verificado** antes de correr (dump con conteos; si quedó vacío, abortar — **4.25**).
- [ ] Toolchain: `adb devices` = `device`, JDK 21, `patrol 3.20` + `patrol_cli 3.11` si `minSdk` < 26, máx. 3 casos por entrypoint (**2.11**, **2.12**, **4.27**).
- [ ] Un recorrido por **rol** del Actor UX, siguiendo el flujo de su ficha (no recorridos inventados).
- [ ] **Capturas de pantalla tomadas en esta corrida** para el manual: `docs/manual/capturas/<rol>/NN_<pantalla>.png` (ver Fase 7).
- [ ] Fila PASS en `docs/evidencias/REGISTRO.md` con el comando, el dispositivo y el entorno.
- [ ] **Patrol retirado** del proyecto (`pubspec`, runner, `androidTest/`) y `flutter analyze` + build release verdes después de quitarlo (**2.10**).
- [ ] Build release final publicado tras la retirada (regla `19`): el APK que se entrega **no** es el que llevaba Patrol.

**Puerta:** recorridos verdes + capturas archivadas + Patrol fuera + release final publicado. Patrol verde **no** sustituye T-PUSH, T-OFFLINE ni el smoke en el teléfono (**4.35**).

## Fase 5 — Staging y aceptación

- [ ] Despliegue automático o reproducible a staging.
- [ ] Migraciones aplicadas en staging y verificadas.
- [ ] Smoke test del flujo crítico pasa.
- [ ] Pruebas de roles, abuso, reglas/RLS y endpoints públicos pasan.
- [ ] Dependencias, secretos y análisis estático revisados.
- [ ] App Check/antiabuso activado cuando aplica.
- [ ] Crash reporting, logs, métricas y alertas funcionan.
- [ ] Pruebas en dispositivos/navegadores objetivo.
- [ ] Usuario responsable acepta criterios funcionales.

**Puerta:** staging representa producción y no tiene defectos críticos abiertos.

## Fase 6 — Producción

- [ ] Aprobación explícita de despliegue.
- [ ] Backup previo y restauración probada cuando aplica.
- [ ] Plan de rollback de app y migración.
- [ ] Variables y permisos de producción revisados por mínimo privilegio.
- [ ] Artefacto firmado/versionado; publicación por canal correcto.
- [ ] Migraciones y despliegue ejecutados de forma reproducible.
- [ ] Smoke test post-despliegue pasa.
- [ ] Monitoreo revisado y responsable informado.

**Puerta:** el servicio está operativo, observable y recuperable.

## Fase 7 — Cierre

- [ ] `EXPEDIENTE_TECNICO.md` refleja lo construido.
- [ ] Manual por rol con **las capturas de la corrida Patrol** (Fase 4E), una por pantalla del flujo de ese rol, en el orden de su ficha UX. N/A si demo rápido sin deliverable de manual.
- [ ] Runbook de operación, backup, rollback e incidentes (N/A si solo demo local).
- [ ] `LECCIONES_APRENDIDAS.md` actualizado de forma generalizada.
- [ ] `docs/BITACORA_DESARROLLO.md` con **todas** las ejecuciones (inicio/fin/minutos) y total para cobro.
- [ ] Resumen cualitativo (1 error / 1 acierto) al cerrar.
- [ ] Si hubo APK: artefacto **nombrado** en carpeta de entrega del cliente.
- [ ] Riesgos aceptados y deuda técnica con responsable/fecha.
- [ ] Etiqueta/release final y artefactos identificados.

## Módulo obligatorio — Auto-update APK (si hay Android APK directo)

> Si el proyecto **no** distribuye APK fuera de tienda: marcar todo `N/A — sin APK directo`.

- [ ] Decisión: APK directo (auto-update ON) / Play o sin Android (`N/A`).
- [ ] Spec `MODULO_ACTUALIZACION.md` seguida.
- [ ] Fuente de verdad: **`versionCode` / `buildNumber`** vs `app_config.version_code` o Remote Config `version_code` (semver `latest_version` solo si `version_code` es null).
- [ ] APK firmado, **misma keystore**; publicación de `version_code` + `sha256` + `apk_url` (build: `--target-platform android-arm64` o split-per-abi arm64).
- [ ] Tras descargar: SHA-256 hex minúsculas; si el remoto no está vacío y no coincide → borrar, no instalar, error en español.
- [ ] Al **cerrar rebanada/módulo** o al anunciar prueba en el teléfono: bump `+N` + build arm64 + Storage + `version_code` + HEAD 200 + REGISTRO, agrupando el turno en un solo publish (regla `19`, `docs/PUBLISH_APK.md`). Docs-only → `N/A` + motivo.
- [ ] Descarga no bloqueante, permisos, prueba en teléfono sin romper la app si falla red. Probar update en **2.º dispositivo** (ficha **2.8**). Keystore **release** (nunca debug; **2.9**).
- [ ] No-op en iOS; no usar si el canal es Google Play.

## Módulo obligatorio — Push + Offline (si dual-app / Android APK)

> Si el proyecto es **web-only** o no tiene par cliente+ops ni APK: marcar `N/A — motivo` en cada ítem.  
> **Fail closed:** sin PASS en REGISTRO (ni N/A+motivo) **no** hay DONE de producto. Nadie entrega la app diciendo “proceso listo” con push u offline a medias.

- [ ] Decisión en perfil: dual-app / APK → puertas ON; web-only u otro → `N/A` + motivo.
- [ ] Spec `docs/specs/MODULO_NOTIFICACIONES_PUSH.md` rellenada (canales, payloads, background, permisos, matriz).
- [ ] **T-PUSH:** cliente → ops (pedido nuevo, incl. background) y ops → cliente (cambio de estado, incl. background) en **dispositivos físicos**; PASS en REGISTRO.
- [ ] Push: emisor = Function/backend (no el teléfono que escribe); tokens en `fcm_tokens`; tema solo si no hay token. Si no llega aviso: logs de la Function + IAM (**4.37**).
- [ ] Spec / guía `docs/OFFLINE.md` aplicada (qué funciona offline, qué **no** fingir, sync, matriz ambas apps, anti-wipe).
- [ ] **T-OFFLINE:** crear/encolar/acción sin red + recuperar online + UI honesta; PASS en REGISTRO.
- [ ] En **modo demo**, si hay cliente+ops: push+offline **no** se saltan sin N/A+motivo (`docs/MODO_DEMO.md`).

## Notas

_(Decisiones, excepciones y pendientes con responsable y fecha.)_

