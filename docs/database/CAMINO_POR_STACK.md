# Camino por stack — rutas D1–D3

> **Plantilla.** Se decide en Fase 2 (Plan) y se registra en `docs/PROJECT_PROFILE.md`.  
> Ficha del stack: `STACK_DB.md`. Pre-flight: `CONECTAR_BD.md`. Backlog: `docs/TASKS.md`.  
> **Puerta DONE:** canónica en `docs/RECETA_MENOS_REWORK.md`. No se copia aquí.

## Regla del kit: siempre nube directa

Solo hay **tres** destinos de datos, y los tres son remotos:

| Ruta | Qué es |
|---|---|
| **D1** | **Firebase en la nube** (Firestore + Auth + Storage + FCM) |
| **D2** | **Supabase en la nube** (Postgres + RLS + Storage) |
| **D3** | **Hosting web / servidor propio** (MySQL/Postgres + API) |

No se usa emulador de Firebase, ni `supabase start`, ni "solo local" como ruta. Se trabaja contra un **proyecto/entorno de dev en la nube**, separado de producción. Lo que aísla es el entorno, no la simulación: las rules, la latencia, la sesión y los permisos reales solo fallan contra la nube (**4.35**), y descubrirlo tarde es el rework caro.

Offline-first **no** es una ruta: es una capacidad del cliente (`docs/OFFLINE.md`, puerta `T-OFFLINE`) sobre cualquiera de las tres.

Si el proyecto necesita otro destino (BD del cliente ya existente, on-premise, sin conectividad), lo dice el usuario y se documenta como excepción en el perfil con motivo.

## Cómo se elige (el agente recomienda, el usuario decide)

Al arrancar un proyecto, el agente **propone una** de las tres con motivo en una frase, no un menú de opciones. El usuario confirma o impone otra. Criterio de la recomendación, en este orden:

1. **¿Hay par cliente+ops con push y tiempo real?** → D1. El push nativo y los streams ya vienen resueltos; montarlos sobre D3 es construir infraestructura.
2. **¿El corazón son consultas, reportes, cruces o permisos por fila?** → D2. Firestore se paga en modelado y en consultas imposibles.
3. **¿Ya existe un servidor/ERP/BD del cliente, o el dato no puede salir de su proveedor?** → D3. Es el más caro en tiempo (auth, API y despliegue se construyen), y solo se elige cuando lo impone la realidad del cliente.
4. **¿Es una web sin app móvil y sin tiempo real?** → D3 si ya hay hosting contratado; D2 si se quiere auth y permisos sin construir backend.

Si dudas entre dos, decide por **operación**: quién mantiene esto en seis meses.

## Cuándo elegir cada ruta

### D1 — Firebase (nube)

- **Necesidad:** móvil primero, tiempo real, push nativo, poca lógica relacional.
- **Costo:** arranque gratuito; Storage y Functions exigen plan de pago — decidirlo en `STACK_DB.md`, no al desplegar.
- **Operación:** consola + CLI; sin servidor que mantener; las consultas complejas se pagan en modelado.
- **Aislamiento:** dos proyectos, `<app>-dev` y `<app>-prod`, con alias de CLI.

### D2 — Supabase (nube)

- **Necesidad:** datos relacionales, reportes, SQL, permisos finos por fila.
- **Costo:** plan gratuito con límites; salto a pago al crecer o al necesitar respaldo formal.
- **Operación:** migraciones versionadas en Git; RLS se escribe tabla por tabla.
- **Aislamiento:** proyecto de dev separado, o **branch** de Supabase para cambios de schema arriesgados.

### D3 — Hosting web / servidor propio

- **Necesidad:** el cliente ya tiene BD/servidor, integración con sistemas internos o exigencia de residencia de datos.
- **Costo:** infraestructura y mantenimiento a cargo del cliente; el desarrollo asume el costo de la capa API.
- **Operación:** hay que construir auth, API y despliegue; nada viene resuelto. Push exige un servicio aparte.
- **Aislamiento:** base y subdominio de dev distintos de los de producción, con credenciales distintas.

## Tabla comparativa

| | D1 Firebase | D2 Supabase | D3 Hosting web |
|---|---|---|---|
| Modelo | Documentos | Relacional | Relacional |
| Auth | Del proveedor | Del proveedor | A construir |
| Permisos | Security Rules | RLS por tabla | En el backend |
| Offline | Caché del SDK + cola propia | Cola propia | Cola propia |
| Push | Nativo (FCM) | Vía función/servicio | A construir |
| Consultas complejas | Débil | Fuerte | Fuerte |
| Esfuerzo de arranque | Bajo | Bajo-medio | Alto |
| Aislamiento de dev | Proyecto `-dev` | Proyecto o branch de dev | Base y dominio de dev |

## Qué implica cada ruta

| Tema | D1 | D2 | D3 |
|---|---|---|---|
| Auth | Proveedor + rol en documento de perfil | Proveedor + rol en tabla de perfil | Implementar sesión y hash |
| Permisos | Rules denegadas por defecto; sin comodines sobre usuarios | RLS activada por tabla; rol no editable por el cliente | Autorización en el servidor, nunca en la UI |
| Offline | Caché del SDK; no fingir éxito remoto | Cola propia + `docs/OFFLINE.md` | Cola propia + `docs/OFFLINE.md` |
| Push | Emisor = Function, nunca el dispositivo que escribe | Función/servicio + tokens | A construir con servicio externo |

Puertas **T-PUSH** y **T-OFFLINE**: obligatorias en par cliente+ops o Android APK directo, en cualquiera de las tres rutas. `N/A` solo con motivo escrito.

## Camino de tareas resultante

`T03` = pre-flight + schema/rules/RLS + seed **en el entorno de dev de la nube**. `T04` = 1 escritura visible desde el dispositivo del perfil contra ese mismo dev.

| Ruta | `T03` (dev en la nube) | `T04` (smoke) |
|---|---|---|
| D1 | Pre-flight ruta A de `CONECTAR_BD.md` + rules desplegadas a `<app>-dev` + pruebas + y − por rol + seed | 1 escritura desde el dispositivo del perfil a dev, confirmada en consola |
| D2 | Pre-flight ruta B + migraciones aplicadas al proyecto/branch de dev + RLS por tabla (+ y −) + seed | 1 escritura desde el dispositivo del perfil a dev, confirmada en el dashboard |
| D3 | Pre-flight ruta C + migraciones versionadas + usuario de app sin DDL + pruebas de permisos contra la BD de dev | 1 escritura por la API contra dev, confirmada en la BD |

Orden completo en `docs/RECETA_MENOS_REWORK.md`; los comandos exactos van en `docs/VERIFICACION.md`.

## Decisión de este proyecto

| Campo | Valor |
|---|---|
| Ruta recomendada por el agente + motivo | _(pendiente)_ |
| Ruta elegida por el dueño | _(pendiente)_ |
| Rutas descartadas y por qué | _(pendiente)_ |
| Proyecto/entorno de **dev** | _(pendiente)_ |
| Proyecto/entorno de **producción** | _(pendiente)_ |
| `T03` / `T04` ajustados en `docs/TASKS.md` | ☐ Sí · ☐ No — motivo: _(pendiente)_ |
| `N/A` declarados (con motivo) | _(pendiente)_ |
