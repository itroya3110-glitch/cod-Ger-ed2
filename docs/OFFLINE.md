# Offline — humo obligatorio (Código Germinación)

> **Puerta obligatoria** cuando el perfil tiene **par cliente+ops** y/o **Android APK**.  
> Tarea: **T-OFFLINE**. Evidencia: PASS en `docs/evidencias/REGISTRO.md`.  
> `N/A` solo con motivo (p. ej. web-only). Regla: `18-push-offline`.  
> Spec push relacionada: `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`.

> **Cómo construir el offline (antes de probarlo): `docs/ARQUITECTURA_OFFLINE.md`.** Este documento es la *puerta* (qué se prueba); la arquitectura es el *patrón* (un id del cliente, dos tablas locales — caché + outbox —, caché antes que nube, upsert con merge, cuatro candados anti-duplicado). Si el perfil promete **escritura offline**, ese patrón es obligatorio: implementarlo mal es lo que produce duplicados y catálogos vaciados.

## Objetivo

Nadie marca DONE / “proceso listo” si la app finge que algo llegó a planta u otro dispositivo cuando solo quedó en cola local.

## Qué debe funcionar offline

| Capacidad | Cliente | Ops | Notas |
|---|---|---|---|
| Abrir app / ver datos ya cacheados | sí / según perfil | sí / según perfil | Lectura stale OK si se etiqueta |
| Crear / encolar acción del flujo crítico | sí (si el perfil lo promete) | sí (si aplica) | Queda en cola local |
| Ver estado de cola (“pendiente de envío”) | **sí** | **sí** | UI explícita |
| Reintentar / sync al volver online | **sí** | **sí** | Idempotente |
| Mensaje claro si no hay red | **sí** | **sí** | Español |

Ajustar filas a lo que el **Clarify** prometió; lo prometido se prueba.

## Qué NO debe fingir éxito

- **No** mostrar «recibido en planta», «enviado al servidor», «ops notificado» si solo hay cola local.
- **No** poner estado remoto definitivo (p. ej. “confirmado”) hasta ack del backend.
- **No** limpiar la cola en silencio si el sync falló.
- **No** usar el mismo copy de éxito online para el caso offline.

Estados sugeridos: `local_pending` → `syncing` → `accepted` / `failed` (nombres del proyecto).

## Anti-patrones (fail closed) — lecciones 3.13, 3.27, 3.28, 3.30

- **Cabecera + líneas:** encolar juntos con `kick: false` y **un solo** sync al final. Ítems **nunca** a `failed` terminal. Si el embed viene `[]`, `select` directo a la tabla de ítems. Un 2.º dispositivo no debe cachear detalle vacío.
- **Pull vacío no borra:** un pull de 0 filas (401 / sesión a medias) **no** dispara reconcile-delete ni tombstones. Tombstone **solo** si el usuario borró (outbox). Evictar caché **nunca** hace `DELETE` remoto.
- **“Ya corriendo”:** si hay un sync en curso, al terminar **correr de nuevo** si hay sesión; no `return` silencioso.
- **Bootstrap:** hidratar si `count local < count remoto` (o `forceRemote` en refresh). `if (local.isNotEmpty) return` oculta imports masivos.
- **UI:** badge “N pend.” **solo offline**. No `await kickSync()` por cada fila de un form (congelar Guardar).
- **E2E:** jamás wipe/reconcile-delete contra producción (**3.29**).

## Sync / recuperación

1. Detectar red (o fallo de API).
2. Vaciar cola en orden; manejar conflictos (last-write / versión).
3. Actualizar UI con resultado real.
4. Si falla: reintento con tope + error en español.

## Matriz de prueba (DoD T-OFFLINE) — ambas apps del perfil

| # | App | Caso | Resultado esperado | PASS |
|---|---|---|---|---|
| 1 | Cliente | Modo avión / sin red → crear o encolar acción | Queda pendiente; UI **no** dice éxito remoto | |
| 2 | Cliente | Volver online | Sync; estado remoto real o error honesto | |
| 3 | Ops | Sin red → acción del flujo (si aplica) | Cola + UI honesta | |
| 4 | Ops | Volver online | Sync OK o fallo visible | |
| 5 | Ambas | Matar app con ítems en cola → reabrir online | Cola no se pierde; sync continúa | |

**DoD exacto:** **PASS en REGISTRO** (humo en dispositivo del perfil / físicos). Sin evidencia → no DONE.

## Relación con demo

Aunque el ritmo sea **demo rápido**, si hay cliente+ops (o APK), T-OFFLINE **no** se omite sin `N/A` + motivo (`docs/MODO_DEMO.md`).

