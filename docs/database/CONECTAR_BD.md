# Conectar la BD — pre-flight antes de tocar la nube

> **Plantilla.** Ejecutar **antes** de escribir schema, rules o seed en la nube (`T03` de `docs/TASKS.md`, Fase 2D de `docs/CHECKLIST.md`).  
> Ruta elegida en `CAMINO_POR_STACK.md`; entornos y servicios en `STACK_DB.md`.  
> **Puerta DONE:** canónica en `docs/RECETA_MENOS_REWORK.md`. No se copia aquí.  
> Secretos y tokens solo en `.env`. El código OAuth va en **tu terminal**, nunca en el chat.

Regla del pre-flight: 2 minutos de comandos evitan una cadena de fallos de 2 horas. Marca `[x]` solo con salida observada.

## Datos del entorno objetivo

| Campo | Valor |
|---|---|
| Ruta | ☐ D1 Firebase (nube) · ☐ D2 Supabase (nube) · ☐ D3 hosting web / servidor propio |
| Entorno de este pre-flight | **Dev/staging en la nube** — **nunca** producción |
| Proyecto de producción (para no confundirlo) | _(pendiente)_ |
| Identificador del proyecto | _(pendiente)_ |
| Región | _(pendiente)_ |
| Dispositivo del perfil para el smoke | _(pendiente)_ |

---

## Ruta A — Firebase (nube directa)

Sin emulador: se trabaja contra un **proyecto dev/staging real**. El aislamiento lo da el proyecto separado, no el emulador.

- [ ] **CLI instalada** — `firebase --version` (anota la versión en `STACK_DB.md`).
- [ ] **Sesión activa** — `firebase login` en terminal propia; si algo falla luego: `firebase login --reauth`.
- [ ] **Existen DOS proyectos**: `<app>-dev` y `<app>-prod` (o el de prod aún no existe) — `firebase projects:list`. Un solo proyecto para todo significa desarrollar sobre datos reales: no se hace.
- [ ] **Alias configurados** — `firebase use --add` para `dev` y `prod`; el comando `firebase use` debe mostrar **dev** durante todo el desarrollo.
- [ ] **Segunda CLI (solo si hace falta IAM/APIs)** — `gcloud auth login` + `gcloud auth application-default login`; misma cuenta que Firebase.
- [ ] **APIs habilitadas** (Firestore, y Storage / Functions / FCM si aplican) — `gcloud services list --enabled`.
- [ ] **Plan de facturación correcto** — Storage y Functions exigen plan de pago; decidirlo en `STACK_DB.md`, no aquí.
- [ ] **Base Firestore `(default)` creada y con región anotada** — `firebase firestore:databases:list`.
- [ ] **Apps registradas** para cada plataforma del perfil (Android / iOS / Web) — `firebase apps:list`.
- [ ] **Config de la app descargada** y en su sitio (`google-services.json` / `GoogleService-Info.plist` / config web).
- [ ] **Auth**: proveedor del perfil activado (p. ej. correo+contraseña) y anotado.
- [ ] **Rules desplegadas a dev** — `firebase deploy --only firestore:rules --project <dev>`. A producción, solo en Fase 6 con aprobación.
- [ ] **Rules probadas contra dev**, casos **+ y −** por rol: la prueba negativa se hace con un usuario del rol que **no** debe poder, y el resultado esperado es `permission-denied`. Si todo pasa, las rules no están filtrando nada.
- [ ] **El proyecto seleccionado es el de dev antes de cada escritura** — `firebase use` (el fallo caro es sembrar o borrar en prod creyendo que era dev).
- [ ] **Seed sintético aplicado en dev** (usuario por rol, `activo` + rol correcto). Nunca datos de clientes reales.
- [ ] **Lectura de comprobación** ajena a la UI (consola o consulta directa) antes de culpar a la pantalla.

> Firestore no precrea colecciones: un proyecto “sin tablas” recién sembrado es normal, no un fallo.

---

## Ruta B — Supabase (nube directa)

Sin `supabase start`: se trabaja contra un **proyecto dev/staging** (o una **branch** de Supabase). El aislamiento lo da el proyecto/branch, no el stack local.

- [ ] **CLI instalada** — `supabase --version`.
- [ ] **Sesión activa** — `supabase login` (token de la organización dueña del proyecto).
- [ ] **Proyecto de dev vinculado** — `supabase link --project-ref <ref-dev>`; confirmar que **no** es el ref de producción antes de cualquier `push`.
- [ ] **Estado de migraciones visible** — `supabase migration list --linked`.
- [ ] **Migración creada y aplicada en dev** — `supabase migration new <nombre>` → `supabase db push`. **`supabase db reset` contra un proyecto remoto borra datos**: no se usa fuera de una branch desechable.
- [ ] **RLS activada tabla por tabla** (no global “ya está”): `ALTER TABLE <t> ENABLE ROW LEVEL SECURITY;` + políticas por rol.
- [ ] **Denegado por defecto verificado**: sin política, la tabla no responde al rol de la app.
- [ ] **Escalado de privilegio bloqueado en servidor** (trigger/política que impida cambiar rol o estado activo desde el cliente).
- [ ] **Claves separadas**: publicable/anon en la app; **`service_role` jamás en el cliente** ni en el repo — solo `.env` de servidor / secretos de CI.
- [ ] **Seed sintético reproducible** aplicado en dev (idempotente, sin datos de clientes reales).
- [ ] **RLS probada contra dev con caso + y −** por rol: sin política, la tabla no responde al rol de la app.
- [ ] **Listados paginados** donde se esperen muchas filas (el backend corta el resultado sin avisar).

> Reparto de canales: tablas/SQL/migraciones por MCP o CLI; secretos de funciones por CLI; ajustes de Auth por su API de gestión. No mezclar sesiones ni organizaciones.

---

## Ruta C — Hosting web / SQL propio

- [ ] **Entorno de dev separado del de producción**: base y dominio/subdominio distintos, con credenciales distintas. Un solo entorno = desarrollar sobre datos reales.
- [ ] **Motor y versión anotados**; usuario de aplicación **sin** permisos de DDL; migraciones versionadas en Git.
- [ ] **Backup probado** antes de cualquier cambio destructivo (**4.25**).
- [ ] **Acceso remoto verificado** desde la máquina de desarrollo (host, puerto, IP permitida, SSL): es el fallo típico del hosting compartido.
- [ ] **Autorización en servidor**, no en el cliente: el navegador o la app pueden mentir sobre su rol.

---

## Errores típicos y qué significan

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| “Permiso denegado” en toda lectura | Rules/RLS deniegan; o el usuario sembrado no está activo / sin rol | Revisar seed (rol + activo) y la política de la tabla; leer el log de rules del panel (regla `22`) |
| Escribí en producción sin querer | Alias/ref apuntando a prod | `firebase use` / `supabase link` antes de cada sesión; prod solo en Fase 6 |
| El proyecto existe pero nada funciona | API sin habilitar, base `(default)` inexistente o app no registrada | Repetir el pre-flight de arriba en orden; no saltar pasos |
| Deploy de storage o functions falla | Servicio no activado o plan de facturación insuficiente | Activar el servicio y decidir el plan en `STACK_DB.md`; reintentar |
| El login de CLI no avanza | Se pegó el código OAuth en el chat, o sesión caducada | Repetir el login en tu terminal; el código es de un solo uso |
| Dos herramientas “autenticadas” y sigue fallando | Sesiones de cuentas distintas / sin credenciales por defecto | Unificar cuenta en ambas CLIs y reautenticar |
| Escritura “exitosa” pero nada en la consola | Error silenciado (`catch` vacío) o escritura contra otro entorno | Quitar el swallow, registrar el error y confirmar el proyecto seleccionado |
| Falla al crear cabecera + líneas | Se sincronizó la cabecera antes de encolar las líneas | Un solo envío al final; ver `docs/OFFLINE.md` |
| Listado siempre con el mismo tope de filas | Límite por defecto del backend | Paginar en bucle hasta agotar |
| 403 al fijar secretos de funciones | Token de otra organización | Token de la organización dueña; revocarlo al terminar |
| Aparecen datos que nadie creó | Seed o catálogo de ejemplo activo en la app | Quitar seeds de la UI; ver `docs/ACTOR_UX_UI.md` §G |

---

## Cierre del pre-flight

Orden obligatorio, sin atajos:

1. **Primero en DEV/STAGING:** schema + migraciones + rules/RLS con pruebas **positivas y negativas** por rol, contra el proyecto de dev.
2. **Después, y solo si (1) pasa:** **1 escritura visible** desde el **dispositivo del perfil** contra **dev/staging** — nunca contra producción.
3. Confirmar el dato en consola/dashboard (no solo “la app no dio error”).
4. Fila en `docs/evidencias/REGISTRO.md` con entorno, comando y resultado.

- [ ] (1) Dev/staging OK (rules/RLS + y −) — evidencia: _(pendiente)_
- [ ] (2) 1 escritura visible desde el dispositivo del perfil contra dev/staging — evidencia: _(pendiente)_
- [ ] (3) Dato confirmado fuera de la app — evidencia: _(pendiente)_
- [ ] (4) Fila registrada en `docs/evidencias/REGISTRO.md`

Sin (1) no se conecta la app. Sin (2) no se declara “datos conectados”. Producción se toca solo en Fase 6, con aprobación explícita.

**Regla del kit:** no se usa emulador ni stack local. La separación real es **proyecto/entorno de dev ≠ producción**, y el smoke siempre ocurre contra la nube desde el dispositivo del perfil, que es donde de verdad fallan las rules, la latencia y la sesión (**4.35**).
