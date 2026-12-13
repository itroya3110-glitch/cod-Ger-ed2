# Spec — Módulo notificaciones push (plantilla)

> **Puerta obligatoria** cuando el perfil tiene **par cliente+ops** y/o **Android APK**.  
> Stack típico: **FCM** (Firebase Cloud Messaging) u equivalente documentado en el perfil.  
> Tarea: **T-PUSH**. Evidencia: PASS en `docs/evidencias/REGISTRO.md` en **dispositivos físicos**.  
> `N/A` solo con motivo (p. ej. web-only / sin par cliente+ops). Regla: `18-push-offline`.

## Objetivo

Que nadie declare “proceso listo” sin push real: el ops se entera de pedidos nuevos y el cliente se entera de cambios de estado **también en background**.

## Canales

| App | Canal / topic / token | Quién recibe |
|---|---|---|
| Cliente | _(p. ej. token FCM del dispositivo / topic user_{id})_ | Usuario cliente |
| Ops / planta | _(p. ej. token FCM / topic ops_{sucursal})_ | Operador |

- Registrar tokens tras login; renovar al refrescar; asociar a usuario/rol. Colección típica: `fcm_tokens`.
- Documentar si hay más de un dispositivo por usuario.
- **Quién envía:** Cloud Function (o backend) al crear/cambiar el pedido. **El teléfono que escribe no manda el push** (falla si se cierra o no tiene permiso de Messaging).
- **Token primero, tema después:** enviar a tokens del rol/usuario. Tema (`operacion` / `cliente_<uid>`) **solo** si no hay tokens. No mezclar topic + token en el mismo envío (aviso doble).
- Suscribir al tema tras login; desuscribir al salir.

## Payloads (mínimo)

| Evento | Dirección | Datos mínimos en el mensaje |
|---|---|---|
| Pedido creado | Cliente → backend → **ops** | `order_id`, estado inicial, resumen |
| Estado cambiado | Ops → backend → **cliente** | `order_id`, **nuevo estado**, timestamp |
| (Opcional) Otros | Según flujo | Sin PII innecesaria en la notificación visible |

Payload data + notification según plataforma; deep link / ruta de apertura documentada.

## Background

- [ ] Ops recibe push con app en **background** / cerrada (pedido nuevo).
- [ ] Cliente recibe push con app en **background** / cerrada (cambio de estado).
- [ ] Foreground: UI o banner coherente (no silencio total sin motivo).
- [ ] Permisos de notificación solicitados; si denegados → mensaje en español + cómo habilitar.

## Permisos

- Android: notificación (13+), canales si aplica.
- iOS (si hay): autorización; sin APNs documentado = N/A de esa plataforma.
- No asumir “permiso ya dado” en el humo: incluir un paso de verificación.

## Matriz de prueba (DoD T-PUSH)

| # | Caso | Resultado esperado | PASS |
|---|---|---|---|
| 1 | Cliente crea pedido (apps en foreground) | Ops recibe push | |
| 2 | Cliente crea pedido (ops en **background**) | Ops recibe push | |
| 3 | Ops cambia estado (cliente en foreground) | Cliente recibe push con **nuevo estado** | |
| 4 | Ops cambia estado (cliente en **background**) | Cliente recibe push con **nuevo estado** | |
| 5 | Sin permiso / token inválido | Error o guía honesta; no fingir envío | |

**DoD exacto:** probado en **dispositivos físicos** (ambas apps si hay par); **PASS en REGISTRO**. Sin evidencia → no DONE.

## Backend (Function + IAM) — no adivinar en el cliente

Si “la Function está desplegada y sin fallos” pero **no llega ningún aviso**:

1. Leer logs primero: `gcloud functions logs read <fn> --gen2 --region=...` (o equivalente).
2. En orgs con `iam.automaticIamGrantsForDefaultServiceAccounts` off, la SA de 2.ª gen (`<PROJECT_NUMBER>-compute@developer.gserviceaccount.com`) queda solo con roles de build/run. Sin **`roles/datastore.user`** la lectura de `fcm_tokens` muere `PERMISSION_DENIED` **antes de enviar**. Sin **`roles/firebasecloudmessaging.admin`** falla FCM. Eso es **IAM**, no rules (el Admin SDK ignora rules).
3. Disparador **tolerante:** try/catch en tokens (`[]` si falla) + tema de respaldo. Así un fallo de Firestore no anula el aviso.
4. Payload `notification` + canal Android. Lecciones **3.33**, **4.37**.

## Fuera de alcance (ejemplos)

- Marketing push masivo.
- SMS/WhatsApp como sustituto de FCM (salvo decisión explícita + N/A FCM con motivo).

