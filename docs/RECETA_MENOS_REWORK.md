# Receta — menos rework (Código Germinación)

Objetivo: atrapar errores baratos temprano. **Este archivo es la fuente única del orden canónico y de la puerta DONE.** El resto del kit lo referencia; nadie copia la tabla.

## Orden canónico

```text
0   Git / secretos
1   Clarify + plataforma + nube/local
2   Specify: G/W/T del flujo crítico
3   Challenge: reglas del flujo crítico (`ANALISIS_REGLAS_NEGOCIO.md` → expediente §6.1)
3b  T-UX  Actor UX (`ACTOR_UX_UI.md` §§B–D): roles/modos, flujo por rol, síntesis
4   Plan: perfil + TASKS + VERIFICACION
5   T01 scaffold → T02 CI (format + analyze + test; build arm64 solo en default)
6   T03/T04 seed + smoke (datos = proyecto de dev en la nube; producto = dispositivo del perfil)
7   T05 auth (+ tests del núcleo auth)
8   T-DATOS contrato de datos (`CONTRATO_DATOS.md`): entidades, campos, estados, permisos, repo+proveedor
8b  T-TEMA tema visual (`TEMA_VISUAL.md`): contexto de uso, marca, color, tipografia, forma, movimiento + galeria aprobada
9   T-UI  Actor UI (`ACTOR_UX_UI.md` §§E–G): ficha por pantalla + matriz `puedeAbrir`
10  T06 flujo crítico en dispositivo (rebanada vertical real; cada pantalla 1:1 con su ficha UI)
11  T-PUSH push bidireccional (FCM o equiv.) si dual-app / APK — o N/A + motivo
12  T-OFFLINE humo offline en dispositivo — o N/A + motivo
13  T07 auto-update solo si Android APK directo (publicar al cerrar rebanada — regla `19`)
14  Módulos: una TODO + DONE + Converge
15  T-E2E  Patrol — ULTIMO paso tecnico: flujo por rol contra dev/staging (jamas prod) + capturas de pantalla
16  Quitar Patrol -> build release final -> publicar (regla `19`)
17  Staging -> produccion
18  Cierre: manuales por rol con las capturas de T-E2E + expediente + bitacora
```

Las cuatro puertas de producto (`T-UX`, `T-DATOS`, `T-TEMA`, `T-UI`) son baratas: se miden en horas. Saltárselas cuesta pantallas reescritas (**4.6**, **4.10**). El tema va antes que la primera pantalla porque cambiarlo después obliga a repasar todas.

## Tamaño del trabajo (para que el proceso no se estire)

| Unidad | Límite | Si se pasa |
|---|---|---|
| Tarea (`TODO`) | cabe en **una sesión** de trabajo y tiene **un** DoD verificable | partirla en dos filas de `TASKS.md` |
| Pantalla | una pantalla del flujo, completa, con dato real | no dividir en "maqueta ahora, datos después" |
| Rebanada / módulo | máx. **6 tareas** entre Converge y Converge | cerrar Converge y abrir módulo nuevo |
| Converge | máx. **5 minutos** de revisión | hay deuda: anotarla en `TASKS.md`, no alargar |
| Flujo crítico (demo) | **un** flujo, T01–T07 | lo demás es fuera de alcance, se escribe en el perfil |

Una tarea que lleva dos sesiones no es una tarea: es un módulo mal descrito.

## Dev en la nube vs prueba de producto

**Siempre conexión directa a la nube** (Firebase, Supabase o hosting web): sin emulador ni stack local. Lo que protege producción es el **entorno de dev separado**, no la simulación (`docs/database/CAMINO_POR_STACK.md`).

| Qué | Dónde | Para qué |
|---|---|---|
| Schema, migraciones, RLS/rules +/− | **Proyecto/branch de dev** en la nube | Datos seguros sin tocar prod |
| Smoke del flujo / DoD de una tarea | **Dispositivo del perfil** | Probar el producto |
| Push (foreground + background) | **Teléfonos físicos** (cliente y ops si hay par) | No declarar "listo" sin notificaciones reales |
| Offline (cola + UI honesta + sync) | **Dispositivo del perfil** (ambas apps si aplica) | No fingir éxito remoto |

- Android APK directo → teléfono físico (+ auto-update + push + offline). No Chrome/AVD como estándar.
- Web → navegador del perfil. Desktop → build nativo. V4/API → contrato/smoke documentado.
- Tras rules/RLS OK en dev (casos + y −) → **1 escritura visible** desde el dispositivo del perfil contra dev/staging, nunca contra prod.

## Puerta DONE (cada tarea crítica) — fail closed

**Tabla canónica del kit.** No marcar `DONE` / PASS si falta alguno. **Sin fila PASS en `docs/evidencias/REGISTRO.md` no hay DONE.**

| # | Control | Evidencia | Aplica |
|---|---|---|---|
| 1 | Analyze del stack (`flutter analyze` u equivalente) exit 0 | local y/o job del remoto | siempre |
| 2 | Tests del **núcleo** del flujo tocado (A1–A6 de `PRUEBAS_AUTOMATIZABLES.md`; crearlos en T05/T06, no "si ya existen") | `flutter test` / job `test` | siempre |
| 2b | **Cobertura de dominio** ≥ umbral del perfil y 0 archivos de dominio sin test: toda función que decide, calcula, valida, transforma o coordina estado sale con test | `scripts/cobertura.ps1` exit 0 / job `cobertura` | proyecto completo |
| 3 | Artefacto + smoke del DoD en el **dispositivo del perfil** | REGISTRO | siempre |
| 4 | Fila PASS en `docs/evidencias/REGISTRO.md` | `scripts/registro.ps1` | siempre |
| 5 | **Contrato de datos** de las entidades tocadas cerrado | `CONTRATO_DATOS.md` §G | si la tarea toca datos |
| 6 | **Ficha UI + visibilidad**: pantalla 1:1 con su ficha, entrada visible, matriz `puedeAbrir` respetada | ficha + nav observada + `scripts/auditar_ui.ps1` exit 0 | si la tarea toca UI |
| 6b | **Tema respetado**: la pantalla lee color/tipografía/radio del tema; sin valores cableados | `scripts/auditar_ui.ps1` exit 0 + ficha de `TEMA_VISUAL.md` | si la tarea toca UI |
| 7 | **Push bidireccional** (T-PUSH) PASS, o `N/A` + motivo | REGISTRO / N/A+motivo | dual-app o APK |
| 8 | **Humo offline** (T-OFFLINE) PASS, o `N/A` + motivo | REGISTRO / N/A+motivo | dual-app o APK |
| 9 | **Artefacto publicado** y probado en el dispositivo del dueño | HEAD 200 + REGISTRO | al cerrar rebanada/módulo o al pedir prueba (regla `19`) |

`CG.implement` no cierra la tarea si falta el REGISTRO. `CG.converge` no cierra el módulo si falta el 9.

**Push:** el emisor es la Function/backend, no el teléfono que escribe. Si no llega nada: logs + IAM de la SA (`datastore.user` + `firebasecloudmessaging.admin`) antes de tocar el cliente (**3.33**, **4.37**).  
**Offline:** un kick para cabecera+líneas; pull vacío **no** borra; tombstone solo si el usuario borró (**3.27**, **3.28**, **3.30**).  
**APK directo:** se publica al cerrar rebanada/módulo o cuando se pide prueba en el teléfono, agrupando el turno en **un** publish. Anunciar "listo para probar" sin publicar es incumplimiento. El APK solo en `build/` no cuenta (regla `19`, `docs/PUBLISH_APK.md`).

## Tests del núcleo (crear en la rebanada)

Cuáles y cómo: `docs/PRUEBAS_AUTOMATIZABLES.md` (A1–A6). Criterio en demo/piloto: **un test solo se escribe si sustituye una observación manual concreta.** En **proyecto completo** se añade el control 2b: toda función de dominio nueva o modificada sale con test y se mide con `scripts/cobertura.ps1`. Pocos tests de dominio:

- Auth / sesión
- Permisos o reglas del flujo crítico
- Validaciones / cálculos que guardan datos
- Versionado auto-update (`versionCode` + hash si aplica)
- (Si aplica) cola offline / estados de sync; los handlers de push no son "tests de widget"
- T-PUSH: IAM/logs de la Function no se sustituyen con un test de widget
- T-OFFLINE: pull vacío no borra; un kick para cabecera+líneas

No un test por widget: se prueba lo que **decide**, no lo que dibuja. Si una regla de negocio vive dentro de un widget, se extrae al dominio y ahí se prueba.

## Rebanada vertical

Antes de la primera pantalla: **Actor UX → contrato de datos → tema → Actor UI** cerrados (`T-UX`, `T-DATOS`, `T-TEMA`, `T-UI`). Maquetar sin ficha UI lleva a pantallas huérfanas (**4.10**); sin contrato de datos obliga a reescribir la pantalla cuando llega el dato real (**4.6**); sin tema cerrado, cada pantalla sale con su propio criterio y el rediseño se paga entero al final.  
UI → auth → autorización → dato → visible en el dispositivo del perfil.  
**Una pantalla a la vez** = una pantalla del flujo crítico **completa** (dato real + acciones), no UI con mocks permanentes.  
Si hay cliente+ops: la rebanada **no** está DONE hasta T-PUSH + T-OFFLINE (o N/A+motivo).

## T-E2E (Patrol) — el último paso, no el primero

E2E **no** es puerta de cada tarea: es el cierre del proyecto, cuando ya no se van a mover las pantallas. Montarlo antes obliga a reescribir los recorridos cada vez que cambia un flujo, y ese es el motivo por el que E2E tiene fama de caro.

Se corre cuando: todos los módulos están en Converge, `cobertura.ps1` está en verde y el flujo crítico ya pasó en el dispositivo.

| Regla | Por qué |
|---|---|
| **Contra dev/staging con seed sintético, jamás producción** | un recorrido que crea/borra a escala destroza datos reales (**3.29**) |
| **Respaldo verificado antes de correr** | si el dump falló o quedó vacío, se aborta (**4.25**) |
| **Fila PASS en `REGISTRO.md`** con el comando y el dispositivo | sin evidencia no cuenta, igual que el resto |
| **Toma las capturas de los manuales en la misma corrida** | es el único momento en que la app recorre todo con datos presentables |
| **Al terminar: quitar Patrol, rebuild release, publicar** | el plugin en `dev_dependencies` igual se registra y rompe el APK release (**2.10**) |

Lo que Patrol verde **no** demuestra: que las rules estén bien, que el push llegue de verdad ni que el update se instale (**4.35**). Eso siguió siendo T-PUSH, T-OFFLINE y el smoke en el teléfono. Patrol confirma que los recorridos no se rompieron entre módulos y deja las capturas; no sustituye ninguna puerta anterior.

Receta operativa (JDK 21, versiones de Patrol, límite de casos por entrypoint): `docs/LECCIONES_APRENDIDAS.md` **4.22** y la crónica **4.29**.
