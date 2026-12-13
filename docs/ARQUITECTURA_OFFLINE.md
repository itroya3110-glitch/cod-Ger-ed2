# Arquitectura offline — principio de construcción

> **Cómo se construye** el offline. `docs/OFFLINE.md` es la puerta (qué se prueba en `T-OFFLINE`); este documento es el patrón que se implementa **antes** de esa prueba.  
> Se aplica cuando el perfil promete **escritura offline en dispositivo** (Clarify C6/§F del contrato). Si el offline es solo lectura cacheada, se usa la parte de caché y se marca `N/A` en outbox con motivo.  
> Regla: `18-push-offline`. Contrato: `docs/CONTRATO_DATOS.md` §F. Lecciones: **3.27**, **3.28**, **3.30**, **3.13**.

En una frase: **un id nacido en el teléfono, una fila de caché, una fila de cola, un upsert con merge.** Todo lo demás (fotos, facturas, rutas) es el mismo patrón aplicado a otra colección.

---

## 0. Decisión fundacional (si se cambia, el resto se rompe)

**No se usa la persistencia nativa del backend** (caché de Firestore, o equivalente). Se apaga en el arranque.

Por qué: esa caché mezcla "lo del servidor" con "lo que el teléfono inventó", no deja decidir el merge y, al fallar una lectura, suele dejar una lista **vacía** que pisa la pantalla. Ese es exactamente el bug de "un solo producto / rutas vacías".

En su lugar, **una sola caja local propia** (SQLite / base relacional embebida) con **dos tablas**, no dos copias del negocio:

| Tabla | Para qué existe | Qué NO es |
|---|---|---|
| `cache_entries` | Último snapshot **leído** (maestros + documentos conocidos) | No es la fuente de verdad |
| `outbox_queue` | Escrituras **aún no confirmadas** en la nube | No es un segundo catálogo |

La fuente de verdad sigue siendo la nube. El teléfono solo tiene **copia de lectura** + **cola de envío**.

Prohibido: activar la persistencia del backend **y** SQLite a la vez. Dos cachés que se pisan.

---

## 1. Arquitectura en una frase

> La pantalla nunca habla con el backend. Habla con una **tienda en memoria**. La tienda lee de la **caché local** (si no hay red) o de la **nube** (si hay red). Toda escritura pasa por **un solo método** `guardar(coleccion, id, payload)` que: 1) actualiza la tienda, 2) guarda en caché, 3) encola en outbox, 4) si hay red, drena.

```text
Pantalla
   ↓
Tienda / servicio (memoria: Articulo, Cliente, Orden…)
   ↓
RepositorioOffline.guardar  ──►  cache_entries  (lectura)
                            ──►  outbox_queue   (escritura pendiente)
   ↓  (solo con red)
NubePersistencia.guardar    ──►  backend .set(merge: true)
```

Si un módulo salta este tubo y escribe el backend directo, **duplica**. La pantalla **no** importa el SDK de la nube.

---

## 2. Los cuatro candados anti-duplicado (esto es lo crítico)

Si falta uno, aparecen dobles.

### Candado A — El id lo crea el cliente, no el servidor

Al crear un pedido, ticket o cliente, el id **ya existe offline** (UUID v4). Ese mismo valor es:

- `id` del documento en la nube
- `client_id` del payload
- `idempotency_key` del payload
- `id` de la fila en `outbox_queue`

Al volver la red **no se crea un documento nuevo**: se hace `set` del **mismo id**.

Prohibido: `add()` / `push()` / auto-id del servidor para algo creado sin red. Genera un segundo documento al reconectar.

### Candado B — La cola tiene clave primaria = `client_id`

Si el usuario toca "Guardar" dos veces con el mismo `client_id`, el insert usa `replace`: **una fila**, último payload. No se apilan dos envíos.

### Candado C — La caché tiene `UNIQUE(coleccion, doc_id)`

Cada documento existe **una sola vez** en disco. Un snapshot nuevo **reemplaza** el payload, no agrega otra fila.

### Candado D — Upsert con merge, nunca insert ciego

Escritura remota siempre `set(..., merge: true)` sobre el `doc.id`. En cada payload van siempre `client_id` e `idempotency_key`. Reintento 1, 2 o 5: mismo documento. No "otro pedido porque falló el primero".

---

## 3. Las dos tablas, campo por campo

### `cache_entries` (lectura)

| Campo | Significado |
|---|---|
| `coleccion` | Colección de negocio (`articulos`, `clientes`, `vehiculos`…) |
| `doc_id` | Mismo id que en la nube |
| `payload` | JSON del documento (mismo mapeo que el backend) |
| `updated_at` | Cuándo se guardó en el teléfono (UTC) |
| `expires_at` | Caducidad. **Leer no borra** lo vencido: se usa como "stale" |

Lectura por defecto: listar **sin filtrar vencidos**. Si el usuario lleva 3 días sin red, sigue viendo el último catálogo. El TTL corto (15–30 min) sirve para **revalidar con red**, no para borrar la UI. Vigencia larga de maestros: días.

### `outbox_queue` (escritura)

| Campo | Significado |
|---|---|
| `id` | = `client_id` (una fila por mutación) |
| `coleccion` + `doc_id` | Destino en la nube |
| `operacion` | `upsert` |
| `payload` | Exactamente lo que se enviará |
| `estado` | `pending` → `synced` o `failed` |
| `intentos` | Tope 5; después se deja de reintentar |
| `ultimo_error` | Diagnóstico, no se traga |

`pending` → hay que enviar · `synced` → la nube lo aceptó (no se reenvía) · `failed` → se reintenta al reconectar, hasta 5.

**Una escritura de negocio = una fila de outbox.** La caché se actualiza en el mismo `guardar`, para que la UI no espere a la nube.

---

## 4. Dos tipos de dato (no se mezclan)

### Tipo 1 — Maestros (se leen mucho, se escriben poco)

Artículos, clientes, vehículos, configuración, fotos.

1. **Con red:** se bajan del backend y se **persisten** en `cache_entries`.
2. **Sin red:** se **hidratan** desde `cache_entries` **antes** de preguntar a la nube.
3. Si la nube falla o devuelve vacío por error → **no se pisa** lo cacheado.

Truco anti-borrado (`listarONulo`):

- `null` = la lectura **falló** (sin red) → no tocar la tienda
- `[]` = la colección **está vacía de verdad**
- `[...]` = snapshot válido → reemplaza

Si se hace `get()` y en el catch se devuelve `[]` y luego `tienda.reemplazar([])`, **se borra el catálogo**. Ese es el bug de "un solo producto / rutas vacías" (**3.28**). Regla: **fallo de lectura = null, no lista vacía.**

### Tipo 2 — Mutaciones (se crean en el teléfono)

Pedidos, ventas, facturas, altas de cliente, gastos.

Flujo: `tienda` → `guardar()` → caché + outbox → (si hay red) drenar. Las integraciones externas (p. ej. facturación) **no** se llaman desde el teléfono: entran por outbox y las dispara el backend al reconectar, sobre el documento que ya tiene id (la Function no crea otro).

---

## 5. Arranque canónico (orden fijo)

En `main` de cada app:

```text
1. WidgetsFlutterBinding
2. arrancarNube()      → backend + persistencia nativa APAGADA
3. arrancarOffline(guardarRemoto, ordenRemoto, conectividad)
4. AuthServicio        → sesión también en disco; si hay sesión, entra sin red
5. Crear tiendas VACÍAS o con semilla mínima
6. runApp(Shell)
```

En el shell:

```text
A. hidratar desde cache_entries     ← el usuario ya ve datos
B. si hay red: hidratar desde nube  ← refresca y vuelve a persistir
C. escuchar snapshots               ← solo aplican si el snapshot es real
D. prefetch de binarios (fotos por URL)
```

**Nunca al revés** (nube primero, caché después): sin red la nube falla, la tienda queda en semilla y "desaparecen" los datos reales.

---

## 6. Escritura paso a paso

1. La UI llama a la tienda (`crearOrden`, `registrarVenta`, `altaCliente`).
2. La tienda **genera el UUID** y actualiza la lista en memoria → la UI pinta al instante.
3. Llama `guardar(coleccion, id, mapa)`.
4. `RepositorioOffline.guardar`: escribe `cache_entries`; escribe/reemplaza `outbox_queue` con `id = client_id`, estado `pending`; si hay red, `drenarCola()` en segundo plano.
5. El usuario ve "Pendiente de envío", **nunca** "la planta ya lo tiene".
6. Al volver la red, el coordinador escucha el cambio de conectividad y drena **una vez** (candado `_sincronizando` para no drenar en paralelo).

Drenado: recorre `pending` + `failed`; éxito → `synced`; error → `failed` + `intentos++`; a los 5 fallos se detiene (no loop infinito).

---

## 7. Merge de estados (por qué no es "el último gana")

Cuando dos dispositivos tocan el mismo documento con **estados de flujo**, no se usa last-write-wins:

1. Gana el **rango más alto** del flujo (`pendiente` < `en_preparacion` < `en_ruta` < `entregado`).
2. Empate → se queda el que **ya estaba en el servidor**.
3. Un estado "lateral" (anulado/faltante) **no baja** un estado avanzado.
4. Campos como foto/GPS: completar huecos, el vacío local **no** borra lo que el servidor ya tiene.

Por eso los documentos con estado van por un drenado aparte del upsert genérico. El resto de colecciones es "mismo id, merge de campos". Copy y transiciones salen de `docs/CONTRATO_DATOS.md` §C.

---

## 8. Conectividad: dos señales, un criterio

| Señal | Para qué |
|---|---|
| Plugin de conectividad del SO | Drenar outbox, revalidar |
| Red real (DNS / ping) | Banner "En línea / Sin conexión" |

`Firebase.initializeApp` (o equivalente) **puede "conectar" sin internet**. Que el SDK arranque **no** significa que haya red. Usar "el backend arrancó" como "hay internet" vacía maestros. Regla, otra vez: **fallo de lectura = null.**

---

## 9. Fotos y binarios sin duplicar

- El **dato** de la foto es una URL de texto en el JSON del documento, una sola vez en `cache_entries`.
- El **binario** lo guarda el gestor de caché de imágenes por URL (no en SQLite: la explota).
- Al persistir el catálogo con red se hace prefetch de cada URL.
- Offline: la tarjeta pide la misma URL; el gestor la sirve del disco. No se re-descarga si la URL no cambió.

---

## 10. Checklist fail-closed (copiar como ley)

Si un ítem no se cumple, el offline falla o duplica.

1. **Apagar** la persistencia nativa del backend.
2. **Una** base local con exactamente esas dos tablas y esas `UNIQUE`.
3. Toda escritura de negocio pasa por **un** `guardar(coleccion, id, data)`.
4. El `id` lo genera el cliente (UUID) **antes** de mostrar el objeto.
5. `client_id` = `idempotency_key` = `outbox.id` = `doc.id`.
6. Upsert remoto con **merge**, nunca `add()`.
7. Reintento = replace de la misma fila de outbox, no insert nuevo.
8. Arranque: **caché primero**, nube después.
9. Lectura remota: `null` si falló; no reemplazar la tienda con `[]` por error.
10. Listeners en vivo: `onError` no vacía listas; solo aplicar snapshot con dato real.
11. Maestros: vigencia larga (días). Outbox: no caduca hasta `synced`.
12. Al reconectar: un solo `drenarCola()` (candado para no drenar en paralelo).
13. La UI no dice "ya está en el servidor" mientras el ítem esté `pending`.
14. La pantalla **no** importa el SDK de la nube.
15. Documentos con estado de flujo: merge por rango, no last-write-wins.

---

## 11. Qué rompería el patrón

- El servidor asigna el id al sincronizar → duplicado.
- Un `get()` fallido tratado como "colección vacía" → desaparecen datos.
- Dos colas (una en la tienda y otra en un sync "por si acaso") → doble envío.
- Persistencia nativa **y** SQLite activas → dos cachés que se pisan.
- Drenar la cola y además volver a `registrar()` al reconectar → segundo documento.
- `last-write-wins` en un flujo con estados → un entregado vuelve a pendiente.

---

## 12. Tests que exige este patrón (cajón A de `docs/PRUEBAS_AUTOMATIZABLES.md`, A4)

Con un doble de red que falla a voluntad, sin backend real:

1. Crear sin red → **1** fila en outbox, estado `pending`; la UI no dice éxito remoto.
2. Guardar el **mismo `client_id`** otra vez → sigue habiendo **1** fila (replace, no insert).
3. Volver la red → **1** sola escritura remota (mismo id, merge).
4. Pull de 0 filas por error → la caché local **no** se borra (**3.28**).
5. Documento con estado: un update de menor rango **no** baja el estado ya avanzado (**merge**).

Estos tests son parte del DoD de `T-OFFLINE`; la observación en dispositivo (matriz de `docs/OFFLINE.md`) sigue siendo obligatoria.

---

## 13. Mapa de piezas (nombres de referencia)

Nombres sugeridos; adaptarlos al proyecto sin cambiar los roles.

| Pieza | Responsabilidad |
|---|---|
| Esquema local | Las dos tablas + `UNIQUE` |
| Repositorio offline | `guardar` (caché + outbox) + `drenarCola` |
| Coordinador de sync | Escucha conectividad, drena una vez |
| Idempotencia | UUID + `conClavesIdempotencia` |
| Caché de maestros | Persistir + `listarONulo` (hidratar sin pisar) |
| Persistencia nube | Upsert con merge |
| Merge de estados | Rango de flujo, completar huecos |

---

## 14. Cuándo aplica y cuándo no

- **Aplica:** el perfil promete crear/editar registros de negocio sin red en un dispositivo (campo, bodega, reparto, POS).
- **Solo caché de lectura:** usar tablas y arranque cache-first; `outbox` puede quedar `N/A` con motivo.
- **Web pura sin promesa offline:** `N/A` completo; anotar motivo en el contrato §F.
- **Backend Supabase / hosting propio:** el principio es idéntico (id del cliente, dos roles de almacenamiento, merge en upsert); cambian los nombres del SDK, no los cuatro candados.
