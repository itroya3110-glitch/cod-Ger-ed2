# Lecciones Aprendidas — Errores y cómo evitarlos / resolverlos

> Documento **vivo** de Código Germinación. Registra errores reales cometidos en proyectos anteriores para: **prevenir** que vuelvan a ocurrir y, si ocurren, tener a mano **cómo resolverlos rápido**.
>
> Formato de cada ficha: **Síntoma → Causa raíz → Cómo evitarlo → Cómo resolverlo**.
>
> Etiquetas de stack: `[General]` · `[Flutter]` · `[Firebase]` · `[Supabase]` · `[Web]` · `[AVD]`. Solo aplica si el proyecto usa ese stack/plataforma (`PROJECT_PROFILE`).
>
> **Regla de Código Germinación:** el asistente **lee este archivo antes de programar** y **agrega lecciones al cerrar** (regla `13`). Sin nombres de apps ni datos sensibles.

## Índice

1. [UI](#1--ui) — **1.14** ink tapado en `ListTile` · **1.15** tokens ≠ HTML Stitch · **1.16** título UUID · **1.17** WebView `intent://` · **1.18** mapa en gris
2. [Entorno y toolchain (build)](#2--entorno-y-toolchain-build) — **2.6** auto-update · **2.7** upload · **2.8** hang 2.º dispositivo · **2.9** Play Protect · **2.10–2.16** Patrol/JDK/USB/`adb` · **2.13** APK sin publicar · **2.14** regla primordial post-tarea · **2.17** APK solo por enlace HTTPS · **2.18** App Links sin verificar · **2.19** config del update (RLS/`GRANT`/0 filas) · **2.20** APK sin `--dart-define`
3. [Base de datos y backend](#3--base-de-datos-y-backend) — Firebase + Supabase · **3.26–3.35** caja, pedidos, E2E≠prod, caché, foto, catálogo fresco, push FCM, arquitectura offline sin duplicar, `.order()` descendente por defecto
4. [Proceso de trabajo y QA](#4--proceso-de-trabajo-y-qa) — MD-first, APK+teléfono · **4.22–4.40** E2E como último paso, crónica de fallos nativos, Patrol ≠ Firestore, IAM de la Function de push, log primero, capturas del manual, paquete de UI de terceros que no compila con el Flutter del perfil
5. [Checklist preventivo](#5--checklist-preventivo)

> **Estándar de Código Germinación 2.4+:** prueba = **APK en teléfono** + auto-update; Stitch = **MD-first** (HTML opcional al final); CI = **GitHub Actions o GitLab CI**.

---

## 1 · UI

### 1.1 `[Flutter]` `borderRadius` con bordes de color no uniformes

- **Síntoma:** consola inundada con `A borderRadius can only be given on borders with uniform colors.` En Android (Impeller) el árbol de render colapsa y arrastra errores secundarios (`RenderBox was not laid out`, `BoxConstraints forces an infinite width`, `Cannot hit test a render box with no size`). En web casi no se nota.
- **Causa raíz:** un `BoxDecoration` con `borderRadius` **y** un `Border` de lados con distinto color/ancho (patrón típico de "franja de acento" a la izquierda). Flutter **prohíbe** `borderRadius` cuando el borde no es uniforme. El antipatrón suele estar **replicado** en varios widgets compartidos.
- **Cómo evitarlo:** si necesitas `borderRadius`, el borde debe ser uniforme (`Border.all(...)`). La franja de acento: `Container` de ancho fijo en `Stack` + `Positioned` + `ClipRRect`, sobre tarjeta de borde uniforme. Un solo widget compartido.
- **Cómo resolverlo:** `DecoratedBox` con `Border.all` + franja `Positioned`/`ClipRRect`. Alternativa: quitar `borderRadius` del `BoxDecoration` y redondear con `ClipRRect` externo.

### 1.2 `[Flutter]` Tarjetas en blanco dentro de un `GridView`

- **Síntoma:** en una grid, las tarjetas aparecen como rectángulos blancos vacíos: se ve el fondo redondeado pero sin texto/íconos.
- **Causa raíz:** usar `Ink` como hijo no posicionado de un `Stack`. Con las constraints de `GridView`/`Stack` no renderiza el contenido. Suele ser regresión al arreglar **1.1**.
- **Cómo evitarlo:** `Container`/`DecoratedBox` para la superficie; ripple con `InkWell` + `Material`. Tras refactor de widget compartido, probar grid, lista, con/sin `onTap`, con/sin acento.
- **Cómo resolverlo:** reemplazar `Ink` por `DecoratedBox`/`Container` (mantener `Material` + `InkWell`).

### 1.3 `[Flutter]` `RenderFlex overflowed by N pixels`

- **Síntoma:** franjas amarillas/negras y `A RenderFlex overflowed by N pixels...`.
- **Causa raíz:** `Row`/`Column` cuyo contenido excede el espacio: textos largos, KPIs/botones sin flexibilidad, listas sin scroll.
- **Cómo evitarlo:** `maxLines` + `ellipsis` o `Flexible`/`Expanded`; `Wrap` para botones; `FittedBox` en números grandes; scroll si el contenido puede crecer. En splash, `Expanded(flex:)` rígidos revientan — probar alturas reales.
- **Cómo resolverlo:** identificar el `RenderFlex` en el log y aplicar `Expanded`/`Flexible`/`Wrap`/`maxLines`/`FittedBox`.

### 1.4 `[Flutter]` Crash por ancho infinito / flex sin límites

- **Síntoma:** `BoxConstraints forces an infinite width` o flex sin límites → pantalla rota.
- **Causa raíz:** widget que necesita ancho acotado (tarjeta/KPI en `Row`, filtro en `trailing`) en contexto no acotado.
- **Cómo evitarlo / resolverlo:** `SizedBox(width:)` o `Expanded`; no meter tarjetas en un `Row` sin límites.

### 1.5 `[Flutter]` Tipo `dynamic` sin genéricos revienta con un cast en runtime

- **Síntoma:** crash al renderizar (`type 'List<dynamic>' is not a subtype of type 'List<DropdownMenuItem<String>>?'`). El fallo es al **construir** el formulario, no al guardar.
- **Causa raíz:** pasar `AsyncValue`, `List`, `Map` **sin genéricos**. `.map(...).toList()` produce `List<dynamic>`; el cast implícito tumba la pantalla.
- **Cómo evitarlo:** nunca pasar esos tipos crudos. `DropdownButtonFormField<T>` exige `List<DropdownMenuItem<T>>`. `strict-raw-types` en `analysis_options.yaml`.
- **Cómo resolverlo:** tipar el parámetro (p. ej. `AsyncValue<List<Category>>`).

### 1.6 `[Flutter]` Subida de imagen que rompe la creación + `context` tras navegar

- **Síntoma:** (a) si falla el upload, se aborta el guardado **después** de crear el registro; (b) `ScaffoldMessenger.of(context)` tras `replace` → ancestor desactivado.
- **Causa raíz:** upload en el mismo `try` que la creación; `context` tras navegación que desmonta el widget.
- **Cómo evitarlo:** crear primero; upload en `try/catch` propio. Capturar `ScaffoldMessenger`/`GoRouter` **antes** de `await`/navegación. `setState` solo si `mounted`.
- **Cómo resolverlo:** registro creado + aviso si falló la foto; `messenger`/`router` locales; snackbar antes de `pop` si no hay `replace`.

### 1.7 `[Flutter]` `Spacer` dentro de `Column` en un `Stack` (NO es bug)

- **Realidad:** no es problema si el `Stack` tiene altura acotada (p. ej. `GridView` con `childAspectRatio` / `mainAxisExtent`). Solo falla si la altura es no acotada: dar `SizedBox(height:)` o no usar `Spacer`. No forzar `StackFit.expand` a la ligera.

### 1.8 `[General]` UI "parecida" pero incompleta

- **Síntoma:** se ve *parecida* a Stitch pero faltan enlaces, indicadores, gradientes; tipografía del sistema; íconos rellenos vs outlined.
- **Causa raíz:** todas las pantallas de golpe sin tema base; auditoría al final como checklist pasivo.
- **Cómo evitarlo:** tema base primero (tokens desde MD). Inventario 1:1. Una pantalla → APK del teléfono → siguiente.
- **Cómo resolverlo:** tema + auditoría por pantalla (regla `09`). Si se adoptó HTML, alinear a ese HTML.

### 1.9 `[Flutter]` Grillas que no se adaptan (`GridView.count` + `childAspectRatio` fijo)

- **Síntoma:** al rotar o estrechar, las columnas no reflow; overflow o tarjetas deformadas.
- **Causa raíz:** `crossAxisCount` + `childAspectRatio` fijos; la altura = anchoCelda ÷ R.
- **Cómo evitarlo / resolverlo:** `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:, mainAxisExtent: alturaFija)`. Centralizar en `AdaptiveGrid`.

### 1.10 `[General]` Botones sin acción

- **Síntoma:** controles que no responden; `onPressed: () {}` / `onTap: () {}` vacíos.
- **Causa raíz:** maqueta fiel con manejadores placeholder.
- **Cómo evitarlo:** ningún control se entrega vacío ni con "próximamente" (**1.13**). Inventario 1:1. Contenedores tipo botón → `InkWell`/`GestureDetector`.
- **Cómo resolverlo:** grep de handlers vacíos; conectar navegación/estado real.

### 1.11 `[General]` Formulario que no guarda por validación poco obvia

- **Síntoma:** "Guardar" no persiste; el usuario no asocia el `SnackBar` breve.
- **Causa raíz:** campo secundario obligatorio (dropdown, check); `return` temprano.
- **Cómo evitarlo:** solo lo imprescindible; etiquetar "(opcional)"; señalar **qué** falta (no solo snackbar).
- **Cómo resolverlo:** separar obligatorio/opcional; defaults; confirmar en BD.

### 1.12 `[Flutter]` Filtros/chips que no responden (área transparente)

- **Síntoma:** el filtro "a veces" funciona solo tocando el texto.
- **Causa raíz:** `GestureDetector` + `Colors.transparent`; `deferToChild` no hace hit-test si `alpha == 0`.
- **Cómo evitarlo / resolverlo:** `HitTestBehavior.opaque` (o `InkWell`/`Material`). Probar tocando los **bordes**.

### 1.13 `[General]` "Disponible próximamente" entregado como listo

- **Síntoma:** el control avisa "próximamente"; la función no existe.
- **Causa raíz:** atajo para pasar la auditoría de "todo botón hace algo".
- **Cómo evitarlo (regla dura):** un botón solo navega, cambia estado/datos o abre diálogo/hoja **funcional**. Fuera de alcance → **quitar** el control. `grep` de `próximamente` / `showEnConstruccion` = 0 antes de cerrar pantalla.
- **Cómo resolverlo:** ajustes = sesión + logout real; buscar = filtro en vivo; "Nuevo" = flujo real; adjuntos = picker + Storage.

### 1.14 `[Flutter]` `DecoratedBox` encima de `ListTile` tapa el ink

- **Síntoma:** `ListTile background color or ink splashes may be invisible`. Tap frágil.
- **Causa raíz:** `DecoratedBox`/`Ink` mal apilado; el splash no encuentra `Material` válido.
- **Cómo evitarlo / resolverlo:** `Material(shape: RoundedRectangleBorder)` + `InkWell`; acento en `Stack` (**1.1**). Probar todas las listas (**1.2**).

### 1.15 `[Flutter]` Tokens de color ≠ clonar el HTML de Stitch

- **Síntoma:** hay tokens/magenta pero splash, login y menús siguen siendo `AppBar` + `ListTile` + `FilledButton`. Cero parecido al mockup.
- **Causa raíz:** se pintó `ThemeData` sobre pantallas viejas y se marcó “estilo Stitch”. El HTML manda **estructura** (cabecera, grilla, cards, pastillas), no solo colores.
- **Cómo evitarlo:** si el usuario pasó HTML a mano, **adaptar pantalla por pantalla al HTML** (regla `07`). Inventario: layout + jerarquía + radios + copy. Los tokens solos no cierran la puerta.
- **Cómo resolverlo:** reconstruir el árbol copiando el HTML. Conservar textos de pruebas. Auditar contra `screen.png` del export, no contra “se ve oscuro”.

### 1.16 `[Flutter]` Título de lista = UUID del documento

- **Síntoma:** el dueño ve un identificador largo (`809925dd-…`) y pide fecha/hora.
- **Causa raíz:** el `id` / `client_id` se pintó como título.
- **Cómo evitarlo / resolverlo:** título = fecha/hora local; código corto (últimos 6 sin guiones) como secundario. Guardar historial de etapas con marca de tiempo.

### 1.17 `[Flutter]` WebView: `ERR_UNKNOWN_URL_SCHEME` con `intent://`

> Condicional: solo si la app abre un sitio de mapas u otra web móvil dentro de un WebView.

- **Síntoma:** «Página web no disponible» / `net::ERR_UNKNOWN_URL_SCHEME` al abrir Maps (u otro sitio) en un WebView.
- **Causa:** el sitio móvil redirige a `intent://…#Intent;scheme=https;package=…` para abrir su app nativa; el WebView no entiende ese esquema.
- **Cómo evitarlo:** antes de usar un WebView para mapas, preguntarse si hace falta (**1.18**: un mapa de teselas con pin suele bastar). Si se usa: interceptar la navegación y convertir `intent://` a `https://` (o `S.browser_fallback_url`) para quedarse dentro.
- **Cómo resolverlo:** `onNavigationRequest` + parser del intent; recargar el `https` si el error es `-10` / `UNKNOWN_URL_SCHEME`.

### 1.18 `[Flutter]` Mapa de Google en gris (logo y controles, sin teselas)

> Condicional: solo si el perfil necesita un mapa.

- **Síntoma:** la pantalla del mapa muestra controles y el logo de Google, pero ningún terreno.
- **Causa:** Maps SDK for Android no habilitado, clave que no autoriza Maps o proyecto de Cloud sin facturación. No es un fallo de código.
- **Cómo evitarlo:** decidir la **variante de mapa en `T-UX`/`T-DATOS`** (¿solo poner/ver un pin, o rutas/Street View?). Para un pin, teselas OSM (`flutter_map`) no piden SDK, clave ni facturación. `google_maps_flutter` solo con SDK + clave + facturación **verificados en el teléfono** antes de maquetar. Caso real: cuatro vueltas (WebView → SDK nativo → mapa gris → OSM) por no decidirlo antes.
- **Cómo resolverlo:** habilitar Maps SDK y facturación, o cambiar a teselas OSM con el pin fijo al centro y moviendo el mapa.

---

## 2 · Entorno y toolchain (build)

### 2.1 `[Flutter]` Gradle / AGP — `compileSdk` y `firebase_storage`

- **Síntoma:** el APK falla con conflictos Gradle/AGP.
- **Cómo evitarlo / resolverlo:** `compileSdk = flutter.compileSdkVersion` (no hardcodear). Quitar `buildConfig` innecesario. No mezclar plugins que fuercen KGP externo.

### 2.2 `[Flutter]` Plugins transitivos incompatibles (`path_provider_android` / `jni`)

- **Síntoma:** APK no compila por `jni` transitivo.
- **Cómo evitarlo / resolverlo:** pinnear en `dependency_overrides` y documentar el porqué.

### 2.3 `[General]` Compilar temprano para el entorno objetivo

Los conflictos de toolchain aparecen tarde si solo pruebas en web. Compila el **artefacto real** (APK Android) **desde temprano**.

### 2.4 `[Flutter]` Dependencias visuales rompen el primer `flutter run`

- **Síntoma:** tras `pub add google_fonts` (u otro cosmético nativo), falla `jni` / `compileDebugJavaWithJavac`.
- **Cómo evitarlo:** `flutter create` → `flutter run` **verde** con deps mínimas; luego features. Tras cada `pub add` nativo: un run inmediato.
- **Cómo resolverlo:** quitar el paquete; fuente local / `ThemeData`; o override documentado.

### 2.5 `[Flutter]` APK release sin permisos de red (“no llega a la nube”)

- **Síntoma:** debug OK; en APK las escrituras a Firestore no llegan sin crash.
- **Causa raíz:** manifiesto sin `INTERNET` / `ACCESS_NETWORK_STATE` explícitos.
- **Cómo evitarlo / resolverlo:** permisos + `google-services.json` + plugin + `minSdk`. Una escritura vista en consola **desde el teléfono**. Feedback visible (**3.8**).

### 2.6 `[Flutter]` `[Firebase]` `[Supabase]` Auto-actualización de APK

> **No es un extra.** Si el perfil reparte Android por APK fuera de Play, este módulo **es el canal de entrega**. Un build que no llega al teléfono **no existe** para el dueño. Firebase: Remote Config + Storage (reglas `12` + `19`). Supabase: `app_config` + Storage. Spec: `docs/specs/MODULO_ACTUALIZACION.md`; runbook: `docs/PUBLISH_APK.md`.

> Kit ≥ 2.12: comparar `versionCode` (`PackageInfo.buildNumber`) vs `version_code` remoto; SHA-256 hex minúsculas si el `sha256` remoto no está vacío. Semver `latest_version` solo si `version_code` es null.

- **Síntoma:** teléfono en versión vieja; diálogo de update no aparece; el agente “terminó” con el APK solo en `build/`.
- **Causas frecuentes:** no se publicó (**2.13**); se subió universal en vez de **arm64**; no se actualizó `version_code`/`apk_url`; mismo `versionCode`; URL privada; keystore distinta; canal Play; `GuardianActualizacion` no-op mientras se publica por APK.
- **Pipeline (fail closed):** bump `+N` → build arm64 → script de subida (máx. 1 objeto actual por app) → SHA-256 + config remota → HEAD 200 + REGISTRO. App: enteros `buildNumber` vs `version_code` → descarga background (regla `05`) → hash → instalar. Fallo de red = continuar. No-op en iOS.
- **Permisos:** `REQUEST_INSTALL_PACKAGES` + “instalar apps desconocidas”. Misma keystore release (**2.9**).
- **Chicken-egg:** UI de update vieja o keystore nueva → instalar a mano desde `apk_url` (**2.8**, **2.9**).

### 2.7 `[General]` `[Flutter]` Uploads grandes (APK): auth OK pero el binario no llega

- **Síntoma:** APK ~20–25 MB timeout 300 s / `Connection was reset` / TUS vuelve a 0 %. Auth y probes de 1 KB OK.
- **Causa:** red lenta (~15 min para 24 MB) + corte a 5 min; cambiar de método a mitad; path con espacios; `SERVICE_ROLE` vacío.
- **Cómo evitarlo:** probe de velocidad; timeout acorde al tamaño; un solo intento largo o Dashboard. No declarar “falta autenticar” si el login ya dio OK.
- **Cómo resolverlo:** intento canónico largo; si reset, **no** repetir el hang. Alternativa: Dashboard → `PATCH app_config`. Verificar URL pública.

### 2.8 `[Flutter]` Auto-update: en un 2.º dispositivo “se cuelga”

- **Síntoma:** teléfono A OK; B (mismo APK) al pulsar actualizar no avanza.
- **Causas:** falta “Instalar apps desconocidas” **por app y dispositivo**; Session API sin feedback; sin timeouts; pantalla bloqueante.
- **Cómo evitarlo:** `canRequestPackageInstalls()` antes de descargar; fases UI (permiso → % → instalador); `ACTION_VIEW` + FileProvider como vía principal; watchdog ~12–20 s; comparar certificados (**2.9**). Probar en **segundo dispositivo limpio**.
- **Cómo resolverlo:** conceder permiso → reintentar. Build anterior al fix → instalar a mano. Firma distinta → desinstalar una vez.

### 2.9 `[Flutter]` Play Protect / “app dañina” en sideload

- **Causa frecuente:** firmado con keystore **debug**; cambio de firma; sideload sin ficha Play.
- **Cómo evitarlo:** `key.properties` + `.jks` gitignored; `isDebuggable = false`; misma keystore; no `grantUriPermission` a todos.
- **Cómo resolverlo:** `apksigner verify --print-certs` no debe decir `CN=Android Debug`. Debug → release: desinstalar una vez. El usuario puede “Instalar de todos modos”.

### 2.10 `[Flutter]` Plugin Patrol rompe el APK release

- **Síntoma:** `package pl.leancode.patrol does not exist` o el plugin aparece en `GeneratedPluginRegistrant`.
- **Causa:** E2E en `dev_dependencies` igual se registra en Android.
- **Cómo evitarlo:** Patrol **solo** en ventana E2E (opcional; no es puerta del kit). Al terminar: quitar `patrol`, runner e `androidTest/` **antes** de publicar.
- **Cómo resolverlo:** `pubspec` limpio → `pub get` → release. No declarar release OK si el plugin sigue.

### 2.11 `[Flutter]` Java 25 (JBR) cuelga Gradle; usar JDK 21

- **Síntoma:** `gradlew` / Patrol eterno en `dependencies`. `JAVA_HOME` = JBR 25+.
- **Cómo evitarlo / resolverlo:** `flutter config --jdk-dir` a Temurin/Adoptium **21**. En la sesión E2E: `$env:JAVA_HOME` = JDK 21 **en el mismo comando**. Matar Gradle colgado.

### 2.12 `[Flutter]` Patrol: clavar 3.20 + CLI 3.11 (no 4.x) si `minSdk` < 26

- **Síntoma:** CLI 4.x incompatible; `minSdk` sube a 26; `PatrolJUnitRunnerFactory` “cannot find symbol”.
- **Cómo evitarlo (solo si se monta E2E):** `patrol: ^3.20.0` + `patrol_cli 3.11.0` si `minSdk` < 26; runner del example **3.20**.
- **Cómo resolverlo:** bajar CLI a 3.11; `flutter clean` + rebuild.

### 2.13 `[General]` `[Flutter]` APK generado y no publicado = trabajo incompleto

> Canal de entrega del kit. Regla `19-publicar-apk-inmediato`.

- **Síntoma:** hay APK en `build/`; el dueño abre la app y **no** ofrece actualizar; el agente deja la subida “para después”.
- **Causa:** se trató el build local como entrega. Faltó Storage + `version_code` mayor + `apk_url` + `sha256`.
- **Cómo evitarlo:** al cerrar rebanada, o en cuanto se vaya a decir “pruébalo en el teléfono”, el **mismo turno** publica (**2.6**). No preguntar “¿lo subo?” si el perfil es APK directo. Fail closed: sin HEAD 200 + config remota + REGISTRO **no** se cierra. `versionCode` siempre sube. Cuenta = la del perfil.
- **Trampa del script:** defaults fijos de `version`/`code` pisan el remoto con un número **menor**. Leer `pubspec.yaml`; fallar si el código no es entero > 0; releer `version_code` remoto y exigir que coincida con `+N`.
- **Cómo resolverlo:** bump `+N`, rebuild arm64, subir, escribir config, HEAD 200, abrir la app y aceptar update.

### 2.14 `[General]` `[Flutter]` Regla primordial: rebanada cerrada = APK publicado

- **Síntoma:** rebanada “hecha” en Git; el teléfono sigue en la versión anterior.
- **Causa:** se confundió “código commiteado” con “producto entregado”.
- **Regla (fail closed):** 1) al cerrar rebanada/módulo o al anunciar prueba = pipeline **2.6** (todas las apps si tocó código compartido), agrupando las tareas del turno en un publish. 2) No decir “listo para probar” sin REGISTRO + HEAD 200. 3) No dejar el APK solo en `build/` ni en el chat. 4) Solo docs → `N/A` + motivo.
- **Matiz (2.16):** publicar por **cada** tarea intermedia que nadie va a probar quema ~15 min por vuelta (**2.7**) sin ganar nada; lo que no se negocia es que nadie anuncie “pruébalo” sin haber publicado.
- **Cómo resolverlo:** repetir el pipeline; confirmar el diálogo de update en el teléfono.

### 2.15 `[Flutter]` El teléfono “está conectado” pero `adb` está vacío

- **Síntoma:** Windows lista el modelo en Bluetooth o USB **Unknown** / `CM_PROB_PHANTOM`. `adb devices` y `flutter devices` no muestran Android.
- **Causa:** Bluetooth o USB fantasma **no** es depuración. Sin “Depuración USB” aceptada, no hay PID ADB. Cable de solo carga = lo mismo.
- **Cómo evitarlo / resolverlo:** exigir `adb devices` = `device` (no `unauthorized`). Desbloquear; Depuración USB; Transferencia de archivos; aceptar RSA. Recién entonces Patrol.

### 2.16 `[Flutter]` Patrol se cuelga en “Executing tests” sin imprimir casos

- **Síntoma:** 10–15 min en `Executing tests of apk…`; 0 nombres. A veces ABI mismatch o `Shell does not have permission to access user N`.
- **Causa:** proceso huérfano de app/`.test`; orquestador quitado; perfil de trabajo (usuario 13+) sin `--user 0`.
- **Cómo evitarlo / resolverlo:** no quitar el orquestador “para ver si pasa”. `am force-stop` + `adb uninstall --user 0 <id>` y `<id>.test`. No esperar > ~90 s sin el primer `🧪`. Lotes de 3 (**4.27**).

### 2.17 `[General]` `[Flutter]` El APK nunca viaja por mensajería: solo enlace HTTPS directo

- **Síntoma:** «Aplicación no instalada» en cada actualización enviada por WhatsApp (o similar), aunque el APK es válido (mismo paquete, misma firma, `versionCode` creciente) y por `adb` siempre instala.
- **Causa:** el canal. La mensajería entrega el archivo por un enlace temporal o lo recomprime; instalar desde ahí falla o deja una copia dañada. No es el artefacto.
- **Cómo evitarlo:** el APK se entrega **solo** por URL HTTPS de descarga directa (la `apk_url` de la config remota). Por mensajería viaja el **enlace**, jamás el archivo. Antes de avisar, `scripts/upload_apk.ps1` comprueba HEAD 200, MIME `application/vnd.android.package-archive`, tamaño y **SHA-256 del archivo descargado de esa URL**. Probar con el **nombre de archivo definitivo**: algunos hostings solo sirven ciertos nombres/extensiones (404 con otro).
- **Cómo resolverlo:** descartar primero el archivo (`apksigner verify --print-certs`, `versionCode`, hash); si es válido, cambiar de canal a enlace y, si el servidor da 404/MIME raro, corregir nombre o `Content-Type` y republicar.

### 2.18 `[Android]` Enlaces web que abren la app: dominio «sin verificar» (estado 1024)

> Condicional: solo si el perfil usa enlaces `https://dominio/...` que deben abrir la app (App Links). Si no, `N/A`.

- **Síntoma:** el enlace muestra el 404 del navegador, un selector «Abrir con» o no abre la app, aunque está instalada. `adb shell pm get-app-links <paquete>` da `1024` en vez de `verified`.
- **Causa:** la app se instaló **antes** de que `/.well-known/assetlinks.json` listara su paquete y su huella de firma; Android verifica al instalar. También ocurre si hay varias apps (una por marca) y el JSON solo lista una.
- **Cómo evitarlo:** el servidor publica `assetlinks.json` con **todos** los paquetes y la huella de la keystore release **antes** de distribuir la app; verificar `Content-Type: application/json` y 200 sin redirecciones. Con una app por cliente, generar el JSON desde el registro de apps, no a mano.
- **Cómo resolverlo:** en teléfonos con la app ya instalada, `adb shell pm verify-app-links --re-verify <paquete>` y comprobar `verified` (suele tardar segundos); en instalaciones nuevas se verifica sola. No dar por bueno `pm resolve-activity`: muestra selector aunque el arranque real abra directo. La prueba que cuenta es el **toque real** (ver leyenda de evidencia en `docs/evidencias/REGISTRO.md`).

### 2.19 `[Supabase]` La config del update no se escribe o no se lee: RLS, `GRANT` y filtro

> Ruta D2 (Supabase) con auto-update. Spec: `docs/specs/MODULO_ACTUALIZACION.md` §Config remota en Supabase.

- **Síntoma A (no escribe):** el APK sube a Storage, pero el `PATCH` de `app_config` no cambia nada. Con `Prefer: return=representation` la respuesta son **0 filas** (PostgREST devuelve 200, no 403); con `return=minimal` ni eso se ve y el script dice PASS. Si se indexa `[0]` a ciegas, muere con «índice fuera de rango».
- **Síntoma B (no avisa):** publicación perfecta (`HEAD` 200, `version_code` remoto mayor) y el teléfono abre en el login y **nunca** ofrece actualizar. En release no hay traza: el fallo se traga en el `catch` del guardián.
- **Causa A:** la migración creó la policy de `SELECT` y ninguna de `UPDATE` para el rol que publica; o el filtro del `PATCH` (`id=eq.1`) no coincide con ninguna fila porque falta el seed.
- **Causa B:** la comprobación corre al arrancar, **antes** del login, con cliente `anon`; la tabla solo se leía como `authenticated`. Y abrirla a `anon` con policy **no basta sin `GRANT SELECT`**: responde `401 permission denied for table …`, que despista hacia la clave.
- **Cómo evitarlo:** la **misma migración** que crea la tabla incluye `GRANT SELECT … TO anon`, policy `FOR SELECT TO anon, authenticated`, policy `FOR UPDATE` para quien publica y la fila seed. `scripts/upload_apk.ps1` ya trata «0 filas» como fallo con la causa escrita, relee el `version_code` y lee la config como `anon`. Pasar `-Changelog` entre comillas simples (con dobles, PowerShell interpreta `$` y el texto llega vacío; el `PATCH` falla o escribe un changelog roto).
- **Cómo resolverlo:** reproducir como anónimo con una petición REST directa y leer el `message` del cuerpo: `permission denied for table` = falta `GRANT`; 0 filas = falta policy o seed. Corregir en una migración nueva (la aplicada no se edita) y repetir el publish.

### 2.20 `[Flutter]` `[Supabase]` APK sin `--dart-define`: la app abre «sin conexión a la nube»

- **Síntoma:** en el APK, al pulsar Entrar sale «Esta versión se armó sin conexión a la nube» (o el login no hace nada). `flutter run` con defines sí funciona.
- **Causa:** `String.fromEnvironment('SUPABASE_URL')` y la clave publicable quedan **vacíos** si el `flutter build apk` no lleva `--dart-define`; el cliente del backend nunca arranca.
- **Cómo evitarlo:** publicar **solo** con `scripts/build_apk.ps1` (lee `.env`, aborta si falta una variable, rechaza claves privilegiadas y verifica firma release). En la app, si las variables están vacías, mostrar un aviso explícito en español en el arranque, nunca un fallo mudo. Nunca cablear `service_role` en el APK.
- **Cómo resolverlo:** rebuild con el script, bump de `versionCode`, republicar.

---

## 3 · Base de datos y backend

### 3.1 `[Firebase]` Login de CLI no interactivo (código OAuth en el chat)

- **Causa:** el código OAuth (`4/0A...`) es de un solo uso y va en la **terminal**, nunca en el chat.
- **Cómo evitarlo:** `firebase login` una vez en terminal propia. Scripts renuevan `access_token`. Si `projects:list` falla: `firebase login --reauth` en terminal externa.

### 3.2 `[Firebase]` Security Rules — comodín demasiado permisivo sobre `users/`

- **Causa:** `match /{collection}/{document=**}` con `allow write` incluye `users`.
- **Cómo resolverlo:** bloque propio para `users/`; excluir `users` del comodín; `isAdminRole()`. `firebase deploy --only firestore:rules`.

### 3.3 `[Firebase]` Storage no activado bloquea el deploy

- Activar Storage en consola (*Comenzar*) antes de `firebase deploy --only storage`.

### 3.4 `[Firebase]` Reads bloqueados si el usuario no está `activo`

- Seed: `activo: true` + `rol` correcto en `users/{uid}`.

### 3.5 `[General]` Confirmar los datos antes de culpar a la UI

Antes de perseguir “no se ve nada”: consulta de solo lectura (REST/Admin/consola). Distingue “no hay datos / permiso denegado” de “crash de render”.

### 3.6 `[Firebase]` Escribir en otra colección desde un rol sin permiso

- **Causa:** el cliente duplica estado en un padre que solo admin puede escribir.
- **Cómo evitarlo:** **derivar** el estado del stream (p. ej. “ocupado” = existe hijo activo). No relajar rules. Si debe ser autoritativo en servidor: Cloud Function, nunca el cliente limitado.

### 3.7 `[Firebase]` Proyecto existe pero no está usable

- **Causa:** hay Project ID sin Firestore API, sin base `(default)`, sin apps.
- **Pre-flight (~2 min):** `projects:list` → `apps:list` → API + `firestore:databases:list` → rules/seed. Ver `CONECTAR_BD.md`.

### 3.8 `[Firebase]` Sync híbrido con errores silenciados

- **Causa:** `catch (_) {}` alrededor del espejo a Firestore.
- **Cómo evitarlo:** si la nube es la verdad → Firestore-first. Prohibido swallow. Smoke: crear en dispositivo y verlo en consola **antes** de cerrar cloud.

### 3.9 `[Firebase]` `firebase open` genérico abre el producto equivocado

Usar comandos/consola del producto concreto (`firestore:databases:*`), no `open` genérico.

### 3.10 `[Firebase]` Cadena de errores al conectar (2 CLIs + APIs)

Pre-flight: `firebase login` + `gcloud auth login` + ADC; APIs habilitadas; `firebase use`. No mezclar sesiones.

### 3.11 `[Firebase]` Storage exige plan Blaze

Decidir Blaze vs Spark en descubrimiento (`STACK_DB.md`). Subir a Blaze y redesplegar.

### 3.12 `[General]` Supabase/PostgREST corta listados en 1000 filas

Paginar `.range(from, to)` en bucle. Helper `fetchAllPages`. No asumir “sin limit = todos”.

### 3.13 `[Flutter]` Offline-first: UI lee local; sync en segundo plano

- Local (Drift/SQLite) + outbox FIFO; UI **siempre** lee local.
- Escrituras: local + encolar; worker online (regla `05`).
- Conflictos: last-write-wins por `updated_at`; no pisar `pending_sync`.
- IDs offline = UUID v4; tombstones al borrar.
- En línea: `await kickSync()`; en multi-delete, un solo kick al final.
- Forms multi-fila: `flush: false` + `kickSyncDeferred()`. **No** `await kickSync()` por ítem.
- **Anti-resurrección:** al borrar, cancelar upserts del mismo id + tombstone. **Nunca** `markDeleted` al evictar caché (un pull incompleto borraría remoto — **3.28**).
- Badge “N pend.” **solo offline** (**3.20**).

### 3.14 `[General]` Escalación de privilegios vía UPDATE de perfil propio

Trigger `BEFORE UPDATE` que bloquee `rol`/`activo` salvo admin/`service_role`. No confiar solo en UI.

### 3.15 `[Supabase]` Canales: MCP vs CLI vs Management API vs SQL

| Canal | Sirve | No sirve |
|---|---|---|
| **MCP** | tablas, SQL, migraciones, deploy Edge | secrets Edge; Auth toggles |
| **CLI** | secrets, link, functions con token | login interactivo sin TTY |
| **Management API** | Auth config (MFA, password, rate limits) | sin token de la org dueña |
| **SQL Editor** | seeds, `UPDATE`/`SELECT` completos | fragmentos (42601) |

Tabla/RLS → MCP. Secrets → CLI. Auth Dashboard → Management API. Privilegio: **3.16** / **3.22**.

### 3.16 `[Supabase]` Edge Secrets: 403 / org incorrecta

Token de la **org dueña**; `secrets set --project-ref`. Nunca valores en git. Revocar token (**3.22**). Fallback: tabla `app_runtime_secrets` (solo `service_role`).

### 3.17 `[Supabase]` Auth config (MFA, password, rate limits, HIBP)

`PATCH …/config/auth` antes de checklist eterno. HIBP puede ser **402** en Free. MFA “solo admin” = producto aparte.

### 3.18 `[General]` `[Supabase]` Stripe: secret en servidor; confirm por API

`sk_` solo en Edge. Checkout → `sessions.retrieve` → billing. Webhook = **opcional**. App al `resumed` o «Ya pagué».

### 3.19 `[Flutter]` Contadores / badges hardcodeados

Todo número de negocio desde query/RPC. Ocultar badge si count=0 (salvo diseño).

### 3.20 `[Flutter]` Badge de sync “pendientes” visible en línea

`await kickSync`; número **solo offline**; en línea solo icono de conectividad.

### 3.21 `[General]` Facturación SaaS mensual

Fijar en descubrimiento: gracia día 1; bloqueo desde día 2; monto = activos × precio; estado canónico en BD tras Stripe.

### 3.22 `[General]` Access Tokens y secretos pegados en el chat

Token **temporal** → una operación → **revocar**. No reimprimir el secret.

### 3.23 `[Firebase]` Proyecto Firestore “sin tablas” no es fallo

Firestore no precrea colecciones. Vacío hasta seed.

### 3.24 `[Firebase]` Bootstrap nube incompleto

Checklist: reauth → APIs → Blaze si aplica → DB → Auth Email → Storage → rules → seed staging.

### 3.25 `[Firebase]` Seed en scripts: logs que corrompen UIDs

Logs a Host/stderr; pipeline solo UID. Re-alinear Auth uid ≡ doc perfil.

### 3.26 `[General]` Cierre de caja: mezclar “ventas entregadas” con “cobrado real”

Una sola fuente: cobros/abonos **aplicados** − gastos del mismo período/forma de pago. `CG.challenge` si la regla es ambigua.

### 3.27 `[Flutter]` `[Supabase]` Pedido (cabecera+líneas) sube sin ítems

- **Causa:** cada `enqueue` disparaba sync: la cabecera subía **antes** de encolar líneas; ítems a `failed` terminal; el 2.º dispositivo cacheaba embed `[]`.
- **Cómo evitarlo:** encolar cabecera + ítems con `kick: false` y **un solo** sync al final; ítems **nunca** a `failed` terminal; tras push comparar count local vs remoto; si embed vacío → `select` directo a ítems.

### 3.28 `[Flutter]` Offline: pull vacío borra caché; sync “ya corriendo” no reintenta

- **Causa:** pull de 0 filas (401) dispara reconcile-delete; `if (_running) return` no reintenta tras login.
- **Cómo evitarlo:** no reconciliar-delete si `rows.isEmpty`. Tras esperar un sync, **correr de nuevo** si hay sesión. Ordenar por `updated_at`. **Nunca** tombstone al evictar caché: solo si hay **delete del usuario** en la outbox. Si el negocio dice “no se eliminan”: ni UI, ni outbox, ni RLS `DELETE`. Un E2E contra prod dispara esto a escala (**3.29**).

### 3.29 `[General]` `[Flutter]` `[Supabase]` E2E / Patrol jamás contra producción

- **Prohibido** wipe / `DELETE` / reconcile-delete contra **producción**.
- E2E que borre o repueble: solo proyecto/branch **QA**. Sin QA → no se corre.
- Excepción del dueño: un test que abre `main()` y **crea** (sin DELETE), documentado en el proyecto. Flag de test: desactivar reconcile-delete.
- Al terminar release: **quitar Patrol** (**2.10**). Respaldo verificado primero (**4.25**).
- Recuperar: parar tests; no re-syncar dispositivos viejos hasta bloquear DELETE; ZIP / PITR / teléfono que **no** haya sincronizado.

### 3.30 `[Flutter]` Offline: “bootstrap solo si la caché está vacía” oculta un import masivo

- **Causa:** `if (local.isNotEmpty) return` nunca vuelve a bajar.
- **Cómo evitarlo:** hidratar si `count local < count remoto` (o `forceRemote` en refresh); paginar por `id`; no pisar `pendingSync`; emitir topics que las listas escuchan.

### 3.34 `[Flutter]` `[Firebase]` Offline que no duplica: un id del cliente, dos tablas locales

- **Síntoma recurrente detrás de 3.27/3.28/3.30:** al reconectar aparecen documentos dobles, o la caché "pierde" el catálogo, o una factura se emite dos veces. Cada caso se parcheaba por separado.
- **Causa raíz común:** no había un patrón único. Se mezclaba la persistencia nativa del backend con un almacén propio, el id lo asignaba a veces el servidor, y las escrituras entraban por más de un camino.
- **Cómo evitarlo (patrón, no parche):** `docs/ARQUITECTURA_OFFLINE.md`. Cuatro candados: (A) id UUID del cliente = `idempotency_key` = `doc.id`; (B) outbox con PK = `client_id`; (C) caché con `UNIQUE(coleccion, doc_id)`; (D) upsert remoto con `merge`, nunca `add()`. Persistencia nativa **apagada**; una sola caja local con dos tablas (caché de lectura + outbox de envío); caché antes que nube; fallo de lectura = `null`, no `[]`; estados de flujo por merge de rango.
- **Cómo resolverlo:** todas las escrituras por un solo `guardar(coleccion, id, data)`; un solo `drenarCola()` al reconectar; tests A4 (crear sin red = 1 fila, mismo id = 1 fila, reconectar = 1 escritura, pull vacío no borra). Es puerta de `T-OFFLINE`, no "después".

### 3.31 `[Flutter]` `[Firebase]` Subida de foto no debe bloquear el alta

Crear/editar el documento primero; foto en `try/catch` propio (`foto_en_cola` → `foto_url`). El cliente ve el producto sin URL hasta que llegue.

### 3.32 `[Flutter]` `[Firebase]` Catálogo semilla + caché de imagen tapados lo de la nube

Con Firestore: arrancar catálogo **vacío**; bajar `Source.server` al abrir el shell con fallback a `Source.cache`. No evict de `ImageCache` en cada snapshot (solo si cambió la URL). No usar fotos de asset como si fueran de planta. Spinner en login Google.

### 3.33 `[Flutter]` `[Firebase]` Push de pedido: Function + token (tema solo si no hay token)

- **Síntoma:** ops no se entera con la app cerrada; el cliente no ve el cambio de estado fuera de la app.
- **Causa:** listen de Firestore solo vive con la app abierta. Enviar el aviso desde el teléfono que escribe falla si se cierra. El tema solo funciona si `subscribeToTopic` ya corrió.
- **Cómo evitarlo:** Cloud Function en `ordenes/{id}` (o colección del flujo); token por usuario/rol en `fcm_tokens`; enviar a tokens. Tema `operacion` / `cliente_<uid>` **solo** si no hay tokens. Payload `notification` + canal Android. **El emisor no manda el push.**
- **Cómo resolverlo:** spec `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`. Suscribir tras login; desuscribir al salir. No mezclar topic + token en el mismo envío (aviso doble). IAM de la Function: **4.37**.

### 3.35 `[Flutter]` `[Supabase]` `.order('columna')` sin `ascending` baja de n a 1

- **Síntoma:** en el teléfono las listas salen del código más alto al más bajo, aunque en SQL `order by codigo` sea ascendente.
- **Causa:** en `postgrest` Dart el default de `.order()` es **`ascending: false`**.
- **Cómo evitarlo:** escribir siempre `.order('codigo', ascending: true)` (o `false` a propósito). `scripts/auditar_ui.ps1` bloquea `.order('x')` sin segundo argumento. Si el orden es de negocio (códigos de un Excel, tallas), ordenar también en memoria.
- **Cómo resolverlo:** pasar `ascending: true` y repetir la lista en el dispositivo.

---

## 4 · Proceso de trabajo y QA

### 4.1 `[General]` Build obsoleto (“no muestra nada”)

Hot restart (`R`) o relanzar. Ante “no aparece nada”: **primero** descartar build viejo.

### 4.2 `[Flutter]` Validar solo en web/AVD y no en APK del teléfono

Errores de Impeller/layout/red aparecen tarde. Entorno = teléfono + APK + auto-update.

### 4.3 `[General]` Distinguir "datos vacíos" de "crash de render"

Siempre dibuja encabezado/KPIs pero pantalla en blanco → crash de layout. Estructura sin filas → datos vacíos. Confirmar datos + leer el log.

### 4.4 `[General]` Refactors de widgets compartidos sin probar todos los usos

Grep de usos + `flutter analyze` + validación visual (grid, lista, acento, `onTap`).

### 4.5 `[Flutter]` `[Web]` Página web en blanco por `flutter run` huérfano

> Solo si el perfil incluye Web.

Debug carga módulos desde DDC. Si `flutter run` muere mal: `index.html` 200 pero página en blanco. Liberar puerto; para demo estable: `flutter build web` + servidor estático.

### 4.6 `[General]` Reescribir la misma pantalla varias veces

Maqueta + placeholders → recablear datos → validaciones. Contradice rebanada vertical + una pantalla a la vez.
Contrato de datos (modelo + repo + provider) **antes** de maquetar. Pantalla = dato real + acciones + estados. Fuera de alcance → quitar control. Borrar `SampleData`.

### 4.7 `[Flutter]` `[Web]` Cambios que no aparecen: service worker

> Solo Web/PWA.

SW cachea `main.dart.js`. Si se ven textos que **ya no están en el código**, es caché. `flutter build web --pwa-strategy=none` o puerto nuevo.

### 4.8 `[General]` El trabajo avanza pero `CHECKLIST.md` queda atrás

Evidencia → checkbox → Fase actual → notas vigentes, **en el mismo turno**. Registro sin checkbox = portal roto. Cerrado en checklist = parte del DoD.

### 4.9 `[General]` Manual describe pantallas que el rol no puede abrir

El manual se escribe desde **entradas visibles** (barra/FAB/menú), no desde Stitch. `AUDITORIA_NAVEGACION.md` al día. Spec manda alcance; la nav lo materializa. Fuente previa: matriz `puedeAbrir` de `docs/ACTOR_UX_UI.md`.

### 4.10 `[General]` Pantalla implementada pero huérfana

DoD de pantalla: datos + acciones + **entrada en nav del rol** + auditoría + manual si aplica. Al crear `GoRoute`, el item de nav va en el mismo turno. Se previene antes de codear con el campo `Cómo se llega` de la ficha UI (**T-UI**, regla `20`).

### 4.11 `[General]` Stitch MD-first

**MD** = fuente de verdad (no bloquea código). **HTML** = opcional al final, a mano. **App** = 1:1 con el MD (y HTML solo si se adoptó). Sin MCP/ID Stitch.

### 4.12 `[Flutter]` `[AVD]` Ruido de emulador tratado como fallo

Estándar = teléfono físico. Si la UI responde, no depurar EGL/Impeller/Play Services. Priorizar `EXCEPTION`/`overflowed`/`borderRadius`.

### 4.13 `[General]` Cerrar la sesión sin bitácora

Fila en `BITACORA_DESARROLLO.md` (tiempos + hitos + errores + aciertos + deuda).

### 4.14 `[General]` No usar MCP/ID Stitch

Implementar desde `PANTALLAS_PARA_STITCH.md`. HTML solo al finalizar el visual, a mano (regla `07`).

### 4.15 `[Flutter]` Auditoría lenta por relanzar el render

Un solo proceso caliente + hot reload. Auditoría **manual** por defecto. Preferir teléfono/APK (**4.17**).

### 4.16 `[General]` Freeze/`dart-define` para splash

Preguntar antes de montar automática. Freeze solo con confirmación explícita.

### 4.17 `[Flutter]` Probar en Chrome/AVD en lugar del APK

Entorno = APK en teléfono + auto-update. Chrome/AVD solo si el perfil es Web o el usuario lo pide.

### 4.18 `[General]` Al cerrar pantallas: publicar APK, no abrir navegador

Publicar (regla `19`) → verificar en el teléfono.

### 4.19 `[General]` No dejar “manual en Dashboard” sin intentar API

Endpoint → MCP → CLI → Management API → token temporal → revocar (**3.22**).

### 4.20 `[General]` SQL de prueba incompleto

Siempre sentencia ejecutable (`UPDATE`/`SELECT` completo). Un fragmento `columna = null` → `42601`.

### 4.21 `[General]` Bitácora de tiempos para cobro

Al inicio/fin de cada sesión Agent: fila (inicio, fin, minutos, hito).

### 4.22 `[Flutter]` Receta E2E nativo (`T-E2E`: último paso del proyecto)

E2E es el **cierre**, no una puerta de tarea: se monta cuando los módulos ya están en Converge y las pantallas no se van a mover. Antes de eso, cada cambio de flujo obliga a reescribir los recorridos. Exige entorno **dev/staging** (nunca prod).

0. Respaldo verificado (**4.25**). Target ≠ prod (**3.29**). Si solo hay prod → **no correr**.
1. `adb devices` = `device` (**2.15**). JDK 21 en `JAVA_HOME` de **esa** sesión (**2.11**).
2. `patrol 3.20` + `patrol_cli 3.11` si `minSdk` < 26 (**2.12**).
3. Tests solo en `integration_test/` (**4.23**).
4. Keys estables; si la key tiene **guiones**, no uses `$(#mi-key)` (**4.26**).
5. `patrol test` contra dev/staging. API 35+: máx. 3 casos por entrypoint (**4.27**). Nombres sin `;` `/` (**4.32**). `--no-label` (**4.28**).
6. Si se cuelga sin `🧪`: uninstall `--user 0` (**2.16**).
7. **Capturas del manual en esta misma corrida** (**4.39**): es la única pasada que recorre todo con datos presentables.
8. Verde → **quitar Patrol** → build release final → publicar (**2.10**, regla `19`). Crónica: **4.29**.

### 4.39 `[Flutter]` Las capturas del manual salen de Patrol, no de golden tests

- **Síntoma:** manuales con capturas que no corresponden a la app real (tipografía de bloques, sin barra de estado, sin datos, tamaño raro), o un manual que se rehace a mano pantalla por pantalla al final del proyecto.
- **Causa:** usar *golden tests* como fuente de capturas. Un golden renderiza **un widget aislado**, con tamaño fijo, datos falsos y sin navegación ni backend; su propósito es detectar regresión visual pixel a pixel, no documentar. Además, sin cargar fuentes reales el texto sale como cajas.
- **Cómo evitarlo:** las capturas del manual se toman en la corrida de `T-E2E` con Patrol (o `integration_test`), que conduce la **app real** en el dispositivo, con navegación real y datos de dev. Una captura por paso del flujo de cada rol, nombradas por rol y orden.
- **Cómo resolverlo:** convención `docs/manual/capturas/<rol>/NN_<pantalla>.png`; el `NN` es el orden del flujo en la ficha UX de ese rol, así el manual se arma en orden sin decidir nada. Tomarlas **antes** de retirar Patrol (**2.10**): si se quita primero, hay que volver a montarlo.
- **Límite honesto:** si no se monta Patrol, la alternativa no es golden: es capturar a mano en el teléfono (`adb exec-out screencap -p > archivo.png`) y archivar igual.

### 4.40 `[Flutter]` Paquete de UI de terceros que resuelve pero no compila con el Flutter del perfil

- **Síntoma:** `pub get` resuelve, pero al compilar: `The argument type 'ThemeData/*1*/' can't be assigned to the parameter type 'ThemeData/*2*/'` (o un `ThemeExtension` que no encaja), con un tipo de `package:flutter/src/material/...` y otro de `package:material_ui/...`.
- **Causa:** desde Flutter 3.47 Material también se publica como el paquete `material_ui`. Un paquete de terceros construido sobre uno y otro sobre el otro dejan dos `ThemeData` con el mismo nombre e incompatibles. Que resuelva dependencias no dice nada: el choque sale al compilar. Es más probable con paquetes de UI antiguos o sin mantenimiento.
- **Cómo evitarlo:** antes de añadir un paquete que toque el tema o los widgets base, **widget test mínimo que lo pinte con el tema real** en el Flutter del perfil (5 minutos). Mirar la fecha del último publish y los avisos del README. Ante dos paquetes de UI que se pisan, elegir uno; no sumar ambos.
- **Cómo resolverlo:** sustituir el paquete por uno mantenido para esa versión de Flutter, o fijar la versión de Flutter y declararlo como excepción en el perfil. No mezclar imports de ambos Material para «hacer que compile».
### 4.23 `[Flutter]` `test_bundle.dart` y rutas con espacios

CLI 3.11 solo normaliza imports bajo `integration_test/`. Un solo directorio. Gitignore `**/test_bundle.dart`.

### 4.24 `[Flutter]` E2E: “Found 0” no significa que el widget no exista

Acordeón colapsado; overlay de dropdown; `ListView.builder` off-screen; snackbar ya se fue. Expandir / texto / scroll; esperar **key/pantalla siguiente**, no el toast.

### 4.25 `[General]` Antes de E2E: respaldo completo de la BD

Dump descargable con conteos verificados. Si el dump falló o quedó vacío → **abortar**. El ZIP no se commitea. El respaldo **no** autoriza E2E contra prod.

### 4.26 `[Flutter]` Patrol: `$(#clave-con-guiones)` no es una key

En Dart, `#cliente-ya-tengo-cuenta` se parsea como restas. Usar `$(find.byKey(const Key('cliente-login-id')))` o helper `k('…')`. No correr `dart format` sobre símbolos rotos.

### 4.27 `[Flutter]` Orquestador Android: se cae al 4.º caso (API 35+)

3 PASS + Gradle 1 + `AndroidTestOrchestrator` FATAL. **No** quitar `clearPackageData` ni el orquestador (eso cuelga 15 min — **2.16**). Máx. **3** `patrolTest` por entrypoint nativo. Lotes.

### 4.28 `[Flutter]` La etiqueta nativa de Patrol hace fallar `textContaining`

El overlay del nombre del caso contiene la palabra buscada. `--no-label`; asserts exactos (`find.text`); no repetir la palabra en el título.

### 4.29 `[Flutter]` Crónica: fallos reales de una corrida Patrol (no repetir)

| # | Qué se vio | Qué no sirve | Qué sí lo cerró |
|---|---|---|---|
| 1 | `adb` vacío; Bluetooth/USB fantasma | Reiniciar solo el demonio `adb` | Depuración USB + MTP + RSA (**2.15**) |
| 2 | CLI 4.x incompatible con patrol 3.20 | Seguir con 4.x | `patrol_cli 3.11.0` (**2.12**) |
| 3 | `JAVA_HOME` = JBR; PATH sí es 21 | Confiar solo en PATH | `$env:JAVA_HOME` = Temurin 21 **en el mismo** comando (**2.11**) |
| 4 | 3 PASS + orquestador FATAL | Quitar `clearPackageData` / orquestador | Máx. 3 casos por archivo (**4.27**) |
| 5 | 15 min en `Executing tests` sin `🧪` | Esperar a Gradle | `uninstall --user 0` (**2.16**) + orquestador + lotes |
| 6 | Lote `Total: 0` | Creer que el lote estaba vacío | Nombre con `;` `/` (**4.32**) |
| 7 | Finder encuentra palabra en overlay Patrol | “La UI ofrece crédito” | Renombrar + `find.text` + `--no-label` (**4.28**) |
| 8 | `analyze` rojo por `#a-b-c` | Bug de producto | `find.byKey` (**4.26**) |
| 9 | `Author identity unknown` | `git config` (prohibido) | `git -c user.name=… -c user.email=…` (**4.30**) |
| 10 | `git push`: `Repository not found` | Recrear el repo | Cambiar cuenta `gh` a la dueña (**4.31**) |
| 11 | `dart format`: path no existe | Rutas de raíz desde cwd de la app | cwd = raíz **o** rutas de esa carpeta (**4.33**) |
| 12 | `flutter test` no resuelve SDK en Windows | — | `${env:PROGRAMFILES(X86)} = 'C:\Program Files (x86)'` |
| 13 | Suite nativa no detecta mayoreo | Pedir 1 unidad | Test con cantidad ≥ umbral de escala (**4.34**) |
| 14 | `permission-denied` en pedido real | “Patrol ya recorrió el flujo” | Suite en memoria ≠ `main()`. Humo en teléfono (**4.35**) |
| 15 | “Catálogo” visible pero vacío | Esperar el label del nav | Pulsar la pestaña; recargar al autenticar (**4.36**) |
| 16 | `$('Pedidos').visible` false | Assert del mosaico sin scroll | Buscador + key; header empuja mosaicos (**4.36**) |

No volver a “probar a ciegas” la columna del medio.

### 4.30 `[General]` Commit sin identidad Git: no reescribir `git config`

Un solo commit con `git -c user.name="<autor del HEAD>" -c user.email="<email del HEAD>"`. No `--global` ni `--local` config.

### 4.31 `[General]` Push `Repository not found` = cuenta de GitHub equivocada

GitHub responde 404 para no filtrar privados. `gh auth status` → switch a la cuenta dueña del remoto (`PROJECT_PROFILE`) → push → volver.

### 4.32 `[Flutter]` Nombres de test con `;` o `/` tumban el lote nativo

JUnit + orquestador parten el nombre. Títulos en castellano plano. Renombrar (`Entrar o Registrarme`).

### 4.33 `[General]` Comandos de format/test con cwd equivocado

O `working_directory` = raíz + `apps/…`, o cwd = app + rutas locales. No mezclar.

### 4.34 `[Flutter]` E2E de 1 unidad no cubre mayoreo

Qty 1: lista = escala. Un test (núcleo o Patrol) con cantidad ≥ umbral; assert del total. Aplicar `precioParaCantidad` en creación y UI.

### 4.35 `[Flutter]` `[Firebase]` Patrol verde no cubre rules ni el envío real

- Suite en memoria **no** llama a `main()` ni a Firebase (**3.29**).
- `allow read` con `resource.data.cliente_id` **falla si el doc no existe**; el `create` nunca corre.
- Segundo `set` es `update`; rules que solo permiten pasar a `anulado` bloquean el confirm.
- **Cómo evitarlo:** no presentar Patrol como humo de nube. `allow get` de doc inexistente para autenticados; `update` idempotente del propio pedido `pendiente`. Humo real: escritura desde el **teléfono** visible en consola.
- `getOrden` trata `permission-denied` como “no existe”. Un test que sí abre `main()` (flag de QA) falla si la planta niega.

### 4.36 `[Flutter]` `[Firebase]` El texto del menú inferior no es la pantalla

`NavigationBar` siempre muestra las etiquetas. Tras login, el índice puede seguir en Cuenta. Streams que exigen `request.auth` mueren en invitado y no se re-suscriben. Dashboards: `scrollUntilVisible` o `Key` en el buscador. No aflojar rules para el test.

### 4.37 `[Firebase]` La Function no envía push: SA sin roles de Firestore/FCM

- **Síntoma:** ningún aviso. Token y tema OK. Function “sin fallos” a simple vista.
- **Causa:** en proyectos bajo **organización**, `iam.automaticIamGrantsForDefaultServiceAccounts` está off. La SA de 2.ª gen (`<PROJECT_NUMBER>-compute@developer.gserviceaccount.com`) queda solo con roles de build/run. Sin `roles/datastore.user` la lectura de `fcm_tokens` muere `7 PERMISSION_DENIED` **antes de enviar**. Sin `roles/firebasecloudmessaging.admin` falla el envío. El Admin SDK **ignora rules**; ese denied es **IAM**.
- **Cómo evitarlo:** leer logs primero (`gcloud functions logs read <fn> --gen2 --region=...`). Verificar roles al crear la Function. Disparador **tolerante**: try/catch en tokens (`[]`) + **tema** de respaldo.
- **Cómo resolverlo:** `gcloud projects add-iam-policy-binding` con `roles/datastore.user` y `roles/firebasecloudmessaging.admin`. Disparo E2E (crear orden → cambiar estado) y logs sin `PERMISSION_DENIED`. Spec: `MODULO_NOTIFICACIONES_PUSH.md`.

### 4.38 `[General]` Se tocó código antes de leer el log

- **Síntoma:** tres o cuatro cambios seguidos “a ver si así funciona”, el fallo sigue igual y ahora hay código nuevo que nadie pidió. A veces el error original ya estaba resuelto y lo tapan los cambios.
- **Causa:** se diagnosticó por intuición. El log existía y nadie lo abrió, o se leyó solo la última línea de una cascada.
- **Cómo evitarlo:** regla `22`. Reproducir → capturar salida completa → **primer** error real → enunciar la causa en una frase → un solo arreglo → repetir el comando. Si el log no alcanza, log temporal en el punto exacto; no adivinar. Comandos por capa: `docs/DIAGNOSTICO_POR_LOGS.md`.
- **Cómo resolverlo:** revertir los cambios especulativos, volver al log, arreglar la causa y verificar con el comando que fallaba. Caso de manual: **4.37** (el aviso no llegaba y la respuesta estaba en los logs de la Function, no en el cliente).

---

## 5 · Checklist preventivo

**Ante cualquier error** `[General]` (regla `22`, ficha **4.38**)
- [ ] Log capturado y leído entero antes de editar nada.
- [ ] Identificado el **primer** error real, no el último de la cascada.
- [ ] Causa enunciada en una frase antes del arreglo.
- [ ] Un cambio a la vez; nada de tanteo.
- [ ] Verificado repitiendo **el comando que falló** + fila en REGISTRO.
- [ ] Sin `catch` vacío ni lint bajado para silenciar el síntoma.

**Antes de programar UI** `[General]`
- [ ] **T-UX cerrado** (`docs/ACTOR_UX_UI.md` §§B–D, regla `20`): roles/modos, flujo por rol, síntesis.
- [ ] **T-DATOS cerrado** (`docs/CONTRATO_DATOS.md`, regla `21`): modelo → repo → provider, campos, estados con copy por app, permisos con caso negativo.
- [ ] **T-UI cerrado** (`docs/ACTOR_UX_UI.md` §§E–G): ficha de la pantalla con `Cómo se llega`, matriz `puedeAbrir`, copy de estados 1:1 entre apps.
- [ ] Tema base desde la ficha de `TEMA_VISUAL.md` (`T-TEMA`) con galería aprobada **antes** de la primera pantalla; HTML solo si se adoptó al final.
- [ ] Todo paquete de UI de terceros añadido se prueba con un widget test mínimo en el Flutter del perfil antes de usarlo (**4.40**).
- [ ] Ninguna pantalla cablea color, tamaño de texto ni radio: todo del tema (regla `23`, `scripts/auditar_ui.ps1`).
- [ ] V1: MD pegable completo → implementar desde MD (sin MCP/ID).
- [ ] Inventario MD + prueba en **APK del teléfono** (regla `09`).
- [ ] Una pantalla a la vez.
- [ ] Auto-update si APK; no Chrome/AVD como estándar (**4.17**).
- [ ] **Regla primordial (2.14 / `19`):** al cerrar rebanada o al anunciar prueba en el teléfono → pipeline APK (Storage + config remota + HEAD 200 + REGISTRO), agrupando el turno en un publish. Anunciar "listo para probar" sin publicar = incompleto (**2.13**).

**Definición de "pantalla terminada"** `[General]` (4.6, 4.9, 4.10)
- [ ] Datos reales por repo/provider (no `SampleData`).
- [ ] Todas las acciones reales. Cero “próximamente”. Fuera de alcance → se quita.
- [ ] Estados loading / vacío / error.
- [ ] Validación que no bloquee en silencio.
- [ ] Hit-test opaco donde el fondo pueda ser transparente.
- [ ] Permisos/rol por rules; estado derivado, no escritura cruzada.
- [ ] Entrada visible en la nav del rol; `AUDITORIA_NAVEGACION.md` al día; visibilidad = matriz `puedeAbrir` (lo prohibido se **oculta**).
- [ ] Un solo primario; destructivos con confirmación; vacíos honestos (invitado sin historial falso); sin demos ni jerga ops en producción.
- [ ] `flutter analyze` limpio + flujo manual.

**Antes de programar UI** `[Flutter]`
- [ ] Un widget de “tarjeta con acento” (borde uniforme + franja). `Material` + `InkWell` (**1.14**).
- [ ] Textos `maxLines`+`ellipsis`; filas `Expanded`/`Wrap`; números `FittedBox`.
- [ ] Grillas con `SliverGridDelegateWithMaxCrossAxisExtent` + `mainAxisExtent`.
- [ ] Ningún `onPressed`/`onTap` vacío.

**Entorno / build** `[Flutter]`
- [ ] Run verde antes de paquetes cosméticos (**2.4**).
- [ ] `compileSdk = flutter.compileSdkVersion`.
- [ ] APK temprano; keystore **release** (**2.9**); update en 2.º dispositivo (**2.8**).
- [ ] APK solo por enlace HTTPS directo, nunca el archivo por mensajería; MIME, tamaño y hash descargado verificados (**2.17**). Si hay enlaces que abren la app: `assetlinks.json` publicado antes de distribuir (**2.18**).
- [ ] Build para publicar solo con `scripts/build_apk.ps1` (claves públicas por `--dart-define`; nunca `service_role`) (**2.20**).
- [ ] Supabase + update: `app_config` con `GRANT`/policy `SELECT` a `anon`, `UPDATE` a quien publica y fila seed; `upload_apk.ps1` relee y lee como `anon` (**2.19**).
- [ ] Si hay mapa: variante decidida en `T-UX`/`T-DATOS` (pin → teselas OSM; Google solo con SDK + clave + facturación verificados en el teléfono) (**1.17**, **1.18**).
- [ ] Al cerrar rebanada (o al pedir prueba): build arm64 → subir + config remota + HEAD 200 (regla `19`, `scripts/upload_apk.ps1`).
- [ ] Smoke cloud desde el teléfono.
- [ ] E2E (`T-E2E`): **último paso**, con módulos ya cerrados. Respaldo (**4.25**); jamás prod (**3.29**); `adb`=`device`; JDK 21; Patrol 3.20/CLI 3.11; máx. 3 casos; **capturas del manual en la misma corrida** (**4.39**); sacar Patrol y publicar el release final al terminar. Patrol verde **no** cubre rules (**4.35**).

**Firebase** `[Firebase]`
- [ ] Pre-flight CLI + APIs + apps + DB `(default)`. Blaze si Storage/Functions.
- [ ] Firestore-first o sync visible; nunca `catch` vacío.
- [ ] Rules `users/` propias; estado derivado (**3.6**).
- [ ] Push: Function + `fcm_tokens`; tema solo fallback (**3.33**). SA con `datastore.user` + `firebasecloudmessaging.admin` (**4.37**). Logs de la Function antes de adivinar en el cliente.
- [ ] Foto no bloquea el alta (**3.31**). Catálogo fresco desde servidor (**3.32**).

**Supabase** `[Supabase]`
- [ ] Canal correcto MCP / CLI / Management API (**3.15**).
- [ ] Paginación `.range()` si >1000 (**3.12**). `.order('col', ascending: …)` siempre explícito (**3.35**).
- [ ] Offline: patrón de `docs/ARQUITECTURA_OFFLINE.md` (id del cliente, caché + outbox, merge, cache-first) (**3.34**); outbox + un kick cabecera+líneas (**3.27**); no wipe en pull vacío (**3.28**); hidratar si `count local < remoto` (**3.30**); badge solo offline (**3.20**).
- [ ] Trigger anti-autoascenso (**3.14**); tokens → revocar (**3.22**).
- [ ] Auto-update `app_config` (**2.6**). E2E ≠ prod (**3.29**).

**Aceleradores** `[General]`
- [ ] Decisiones + stack en `PROJECT_PROFILE.md`.
- [ ] Seed + roles día 1 si es demostrable.
- [ ] Fila en `BITACORA_DESARROLLO.md`.

**Tipos / Dart** `[Flutter]`
- [ ] No pasar `AsyncValue`/`List`/`Map` sin genéricos.
- [ ] Upload de archivo opcional y no bloqueante.
- [ ] Capturar messenger/router **antes** de `await`/navegación.

**QA / proceso** `[General]`
- [ ] Hot restart antes de reportar bugs de UI.
- [ ] “No muestra nada”: build obsoleto + confirmar datos.
- [ ] Cierre documental del incremento (**4.8**): REGISTRO + CHECKLIST en el mismo turno.
- [ ] Manual = entradas observables (**4.9**, **4.10**).
- [ ] Stitch: MD → app 1:1; HTML opcional (**4.11**).
- [ ] Antes de `T-E2E`: *¿este entorno es dev/staging o producción?* Prod → abortar.
- [ ] Capturas del manual: de la corrida Patrol, nunca de golden tests (**4.39**).
- [ ] Datos: entorno de **dev en la nube** ≠ producción; sin emulador ni stack local.
- [ ] Nunca secretos en el chat sin revocar (**3.22**).
- [ ] Timeouts de exploración ≤ 5 min; upload de APK puede necesitar ~15 min (**2.7**).

---

## Cómo crece este documento

Al **cerrar cada proyecto** (Fase 4/5), el asistente debe:

1. Revisar los errores encontrados.
2. Agregar una ficha **generalizada** (sin nombre de app ni datos sensibles).
3. Si el error ya estaba fichado, reforzar esa ficha; no duplicar.
4. Actualizar el checklist preventivo si nace una regla general.

---

## Referencias del proyecto

- Expediente: [`docs/EXPEDIENTE_TECNICO.md`](EXPEDIENTE_TECNICO.md)
- Progreso: [`docs/CHECKLIST.md`](CHECKLIST.md)
- Evidencias: [`docs/evidencias/REGISTRO.md`](evidencias/REGISTRO.md)
- Producto/UI: [`docs/ACTOR_UX_UI.md`](ACTOR_UX_UI.md) (T-UX / T-UI, regla `20`)
- Datos: [`docs/CONTRATO_DATOS.md`](CONTRATO_DATOS.md) (T-DATOS, regla `21`)
- Push: [`docs/specs/MODULO_NOTIFICACIONES_PUSH.md`](specs/MODULO_NOTIFICACIONES_PUSH.md) · Offline: [`docs/OFFLINE.md`](OFFLINE.md)
- Auto-update: reglas `12` y `19`, fichas **2.6–2.9**, **2.13–2.14**
- Deuda del molde: [`docs/DEUDA_CODIGO_GERMINACION.md`](DEUDA_CODIGO_GERMINACION.md)
- Reglas: `13-lecciones-aprendidas.mdc`, `18-push-offline.mdc`, `19-publicar-apk-inmediato.mdc`, `20-actor-ux-ui.mdc`
- Bitácora: [`docs/BITACORA_DESARROLLO.md`](BITACORA_DESARROLLO.md)
