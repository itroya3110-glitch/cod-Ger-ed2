# Stack de datos — ficha del proyecto

> **Plantilla.** Rellenar en Fase 2 (Plan) y cerrar en **Fase 2D** de `docs/CHECKLIST.md`.  
> Elegir la ruta en `CAMINO_POR_STACK.md`; ejecutar el pre-flight en `CONECTAR_BD.md`.  
> **Puerta DONE:** canónica en `docs/RECETA_MENOS_REWORK.md`. No se copia aquí.  
> `N/A` siempre con motivo escrito. Secretos solo en `.env` (nunca en docs ni en el chat).

## 1. Motor elegido

| Campo | Valor |
|---|---|
| Ruta (D1–D3) | _(pendiente)_ |
| Motor | ☐ D1 Firebase (nube) · ☐ D2 Supabase (nube) · ☐ D3 hosting web / servidor propio |
| Motivo de la elección (necesidad / costo / operación) | _(pendiente)_ |
| Plan de facturación | ☐ Gratuito · ☐ Pago (Blaze / Pro) — motivo: _(pendiente)_ |
| Región / residencia de datos | _(pendiente)_ |
| Fuente de verdad del dato | ☐ Nube · ☐ Local (offline-first) · ☐ Híbrido documentado |
| Contrato de datos | `docs/CONTRATO_DATOS.md` |

> Si el motor exige plan de pago para algún servicio (p. ej. Storage), decidirlo **aquí**, no al desplegar.

## 2. Entornos

Dos entornos, ambos en la nube. **Sin emulador ni stack local** (`CAMINO_POR_STACK.md`). Nunca probar contra producción.

| Entorno | Qué es | Dónde vive | Quién escribe | Datos |
|---|---|---|---|---|
| Dev / staging | Proyecto, branch o base **separada** en la nube. Aquí se prueban **schema, migraciones y rules/RLS** (+ y −) y va la **1 escritura visible** desde el dispositivo del perfil. | _(pendiente)_ | Dev con credencial propia | Seed sintético |
| Producción | Datos reales. Solo con aprobación explícita (Fase 6). | _(pendiente)_ | Despliegue aprobado | Reales |

- [ ] Dev/staging está **separado** de producción: identificadores distintos anotados arriba, y el comando que selecciona entorno (`firebase use` / `supabase link` / credenciales) se verifica **antes** de cada sesión de datos.
- [ ] Ningún identificador de producción está cableado en el código de la app.

## 3. Servicios necesarios

| Servicio | ¿Se usa? | Entorno | Notas |
|---|---|---|---|
| Auth / identidad | ☐ Sí · ☐ No | _(pendiente)_ | Proveedores, roles y claims: _(pendiente)_ |
| Base de datos | ☐ Sí · ☐ No | _(pendiente)_ | Colecciones/tablas del flujo crítico: _(pendiente)_ |
| Storage / archivos | ☐ Sí · ☐ No | _(pendiente)_ | Tamaño máx., tipos, ¿requiere plan de pago?: _(pendiente)_ |
| Functions / backend | ☐ Sí · ☐ No | _(pendiente)_ | Lo que el cliente **no** puede hacer: _(pendiente)_ |
| Realtime / streams | ☐ Sí · ☐ No | _(pendiente)_ | Qué pantalla lo consume: _(pendiente)_ |
| Push (FCM o equiv.) | ☐ Sí · ☐ No | _(pendiente)_ | Emisor = Function/backend. Ver `docs/specs/MODULO_NOTIFICACIONES_PUSH.md` |
| Offline / cola local | ☐ Sí · ☐ No | _(pendiente)_ | Ver `docs/OFFLINE.md` |
| Config remota (auto-update APK) | ☐ Sí · ☐ No | _(pendiente)_ | `version_code`, `apk_url`, `sha256` |
| Observabilidad (logs, crash) | ☐ Sí · ☐ No | _(pendiente)_ | _(pendiente)_ |

Cada `No` lleva motivo. Un servicio marcado `Sí` sin entorno asignado no está decidido.

## 4. Migraciones y versionado

| Campo | Valor |
|---|---|
| Herramienta de migración | _(pendiente)_ |
| Carpeta / convención de nombres | _(pendiente — p. ej. `NNNN_descripcion`, orden creciente)_ |
| ¿Van en Git? | ☐ Sí (obligatorio) · ☐ No — motivo: _(pendiente)_ |
| Cómo se aplica en dev/staging | _(pendiente — comando exacto)_ |
| Cómo se aplica en producción (Fase 6, con aprobación) | _(pendiente — comando exacto)_ |
| Reversibilidad | ☐ Down script · ☐ Solo forward + backup previo — motivo: _(pendiente)_ |
| Cambio destructivo (drop/rename) | Requiere backup probado + aprobación anotada en `docs/evidencias/REGISTRO.md` |

Reglas:

- Una migración = un cambio con nombre. Una migración ya aplicada a dev **no se edita**: se corrige con otra migración.
- Firestore/NoSQL sin migraciones formales: registrar el cambio de forma del documento en `docs/CONTRATO_DATOS.md` y el script de backfill en el repo.
- Comandos exactos duplicados en `docs/VERIFICACION.md` (= jobs de CI, `docs/CI_CD.md`).

## 5. Seed sintético reproducible

Obligatorio el **día 1**: sin usuarios/roles de prueba no se puede probar permisos.

| Campo | Valor |
|---|---|
| Script / comando | _(pendiente)_ |
| Idempotente (se puede correr 2 veces) | ☐ Sí · ☐ No — motivo: _(pendiente)_ |
| Usuarios de prueba (uno por rol) | _(pendiente — rol y estado activo, sin nombres reales)_ |
| Datos de negocio mínimos | _(pendiente)_ |
| Origen de las contraseñas | `.env` local. Nunca en docs ni en el chat. |
| Entornos donde corre | ☐ Dev/staging · **Nunca** producción |

- [ ] Los datos son **inventados** (sin clientes, personas ni importes reales).
- [ ] El usuario sembrado queda **activo** y con **rol** correcto, o las lecturas fallarán por rules.
- [ ] El seed **no** es visible ni ejecutable desde la UI de producción (ver `docs/ACTOR_UX_UI.md` §G).

## 6. Reglas / RLS / autorización

| Campo | Valor |
|---|---|
| Mecanismo | ☐ Security Rules · ☐ RLS por tabla · ☐ Autorización en backend · ☐ Otro: _(pendiente)_ |
| Archivo(s) en el repo | _(pendiente)_ |
| Fuente de los permisos | Matriz `puedeAbrir` de `docs/ACTOR_UX_UI.md` §F |
| Denegado por defecto | ☐ Sí (obligatorio) · ☐ No — motivo: _(pendiente)_ |
| Escalado de privilegio bloqueado en servidor | ☐ Sí · ☐ No — motivo: _(pendiente)_ |

- [ ] Sin comodines que abarquen la tabla/colección de usuarios o de roles.
- [ ] El rol / estado activo **no** se puede cambiar desde el cliente (regla en servidor, no en la UI).
- [ ] Pruebas **positivas y negativas** por rol pasan contra **dev/staging** antes de tocar producción. La negativa es la que vale: un rol que no debe poder, no puede.
- [ ] Rules/RLS se despliegan a dev/staging **antes** que a producción.
- [ ] Si hay config remota del update (Supabase `app_config`): la migración que crea la tabla incluye `GRANT SELECT` + policy de `SELECT` para `anon`, policy de `UPDATE` para quien publica y la fila seed (`docs/specs/MODULO_ACTUALIZACION.md` §Config remota en Supabase, ficha **2.19**). Es la excepción a «denegado por defecto» que **sí** se abre a `anon`: solo lectura y solo esa tabla.
- [ ] Lecturas ordenadas con `.order('col', ascending: …)` explícito: el default de postgrest Dart es descendente (ficha **3.35**).

## 7. Credenciales privilegiadas

| Credencial | Quién la tiene | Dónde vive | Nunca |
|---|---|---|---|
| Clave de servicio / `service_role` / Admin SDK | _(pendiente — rol humano u operador)_ | `.env` local / secretos de CI | En el cliente de la app, en el repo ni en el chat |
| Clave pública / publicable / anon | App | Config de la app | Sin rules/RLS detrás |
| Token de CLI / Management API | _(pendiente)_ | Sesión temporal | Reutilizado sin revocar tras la operación |

- [ ] La app **no** contiene ninguna credencial privilegiada (verificado por búsqueda en el código).
- [ ] `.env` está ignorado por Git; `.env.example` sin valores reales.
- [ ] Tokens temporales revocados al terminar la operación.
- Detalle de riesgos y políticas: `docs/SEGURIDAD.md`.

## 8. Notas y decisiones

_(pendiente — decisiones, `N/A` con motivo, deuda de datos con responsable y fecha.)_
