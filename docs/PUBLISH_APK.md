# Runbook — Publicar APK (canal directo, fuera de Play)

Aplica **solo** si el perfil reparte Android por APK fuera de Play. Si no: `N/A — sin canal APK directo` en `docs/CHECKLIST.md` y en `docs/evidencias/REGISTRO.md`.

Módulo en la app: `docs/specs/MODULO_ACTUALIZACION.md`. Script: `scripts/upload_apk.ps1`. Puerta DONE: `docs/RECETA_MENOS_REWORK.md`.

## Cuándo se publica

| Situación | ¿Publicar? |
|---|---|
| Cierre de **rebanada** o de **módulo** | **Sí** — un solo publish con todas las tareas del turno |
| Se pide **prueba en el teléfono** | **Sí**, antes de contestar |
| Tarea suelta a mitad de un módulo | No hace falta; se agrupa en el publish del cierre |
| Cambio **solo de docs** | No → `N/A` + motivo en el REGISTRO |

**Fail closed:** anunciar "listo para probar en el teléfono" sin publicar es incumplimiento. El APK que queda solo en `build/` **no cuenta**.

## Pasos

### 1. Decidir

Confirmar con la tabla de arriba. Si es `N/A`, escribir la fila con el motivo y terminar aquí.

### 2. Bump de versión — `version: X.Y.Z+N`

Primero **consultar el `version_code` remoto**, nunca elegir `N` de memoria:

| Backend | Cómo leer el remoto |
|---|---|
| Firebase | Consola → Remote Config → parámetro `version_code`; o `firebase remoteconfig:get` |
| Supabase | `select version_code from app_config;` (SQL editor o CLI) |

Reglas: `N` entero **mayor** que el remoto. Nunca reutilizar ni bajar. Si no se puede leer el remoto, **abortar** y avisar; no asumir un número.

Editar `pubspec.yaml`: `version: X.Y.Z+N`.

### 3. Build arm64 con keystore **release**

```powershell
./scripts/build_apk.ps1 -Backend supabase   # o firebase; -Define NOMBRE para variables publicas extra
```

`build_apk.ps1` es la **única** vía de build para publicar: lee `.env`, inyecta las claves **públicas** con `--dart-define`, aborta si falta una o si alguna parece privilegiada (`service_role`, secretos), exige `android/key.properties` y verifica que la firma no sea debug. Un `flutter build apk` suelto deja `String.fromEnvironment` vacío y la app abre «sin conexión a la nube» (ficha **2.20**). Equivale a `flutter build apk --release --target-platform android-arm64 --dart-define=...`.

Split-per-abi vale si se conserva el arm64. Keystore release del perfil (`key.properties` + `.jks` fuera del repo). Nunca debug.

Verificar la firma: `apksigner verify --print-certs <apk>` no debe decir `CN=Android Debug`.

### 4. SHA-256 en hex minúsculas

```powershell
(Get-FileHash .\build\app\outputs\flutter-apk\app-release.apk -Algorithm SHA256).Hash.ToLowerInvariant()
```

### 5. Subir a Storage — **un solo objeto actual por app**

Ruta típica: `apk/releases/<app>/app-release.apk`. Borrar o sobrescribir el anterior: dejar varios objetos "actuales" confunde al script y al teléfono.

### 6. Escribir la config remota

| Campo | Valor |
|---|---|
| `version_code` | `N` (entero, el del paso 2) |
| `apk_url` | URL pública del objeto subido |
| `sha256` | hash del paso 4, hex minúsculas |
| `changelog` | 1–2 líneas en español, legibles por el dueño |

Firebase: Remote Config. Supabase: fila de la tabla `app_config` (`docs/database/STACK_DB.md`).

Tras escribir, `upload_apk.ps1` **relee** el `version_code` remoto y exige que sea el publicado; en Supabase además exige que el `PATCH` devuelva la fila (0 filas = no se escribió nada) y lee la tabla **como `anon`** (con `SUPABASE_PUBLISHABLE_KEY`), porque la app comprueba el update antes del login (ficha **2.19**). La tabla debe nacer con `SELECT` para `anon` + `GRANT` y `UPDATE` para quien publica: `docs/specs/MODULO_ACTUALIZACION.md` §Config remota en Supabase.

`-Changelog` va entre **comillas simples** (`'Cierre de pedidos: $ y tildes'`): con comillas dobles PowerShell interpreta `$` y el texto llega vacío o cortado.

### 7. Verificar `HEAD` 200

```powershell
Invoke-WebRequest -Method Head -Uri "<apk_url>" | Select-Object StatusCode
```

Debe ser `200`. Si es 403/404, la URL no es pública: arreglar permisos antes de seguir.

Además, `upload_apk.ps1` exige (ficha **2.17**):

- `Content-Type: application/vnd.android.package-archive` (otro MIME = el teléfono no lo trata como APK).
- `Content-Length` igual al tamaño del archivo local (subida completa).
- **SHA-256 del archivo descargado de la URL pública** igual al local (`-SinDescarga` solo en redes muy lentas).
- Probar con el **nombre de archivo definitivo**: algunos hostings solo sirven ciertos nombres y dan 404 con otro.

**Entrega al usuario:** solo la `apk_url` HTTPS. **Nunca** el APK como archivo por WhatsApp, Telegram o correo: falla con «Aplicación no instalada» aunque el APK sea válido (**2.17**).

### 8. Fila PASS en el REGISTRO

Columnas de `docs/evidencias/REGISTRO.md`: `Fecha | Fase / Tarea | Comando o acción | Resultado | Entorno / dispositivo | Commit / artefacto | Pipeline | Notas`.

```powershell
.\scripts\registro.ps1 -Tarea "T07" -Manual "APK publicado: versionCode=<N>, sha256=<hash>, HEAD 200" -Entorno "Android físico" -Resultado PASS
```

El script `upload_apk.ps1` imprime la fila lista para pegar. El update **instalado en el segundo teléfono** es una fila aparte. Sin fila PASS **no hay DONE**.

Todo lo anterior lo automatiza `scripts/upload_apk.ps1` (pasos 4–8), que además imprime la fila lista para pegar.

## Errores típicos

| Error | Síntoma | Arreglo |
|---|---|---|
| `versionCode` repetido | El teléfono no ofrece actualizar aunque el APK es nuevo | Bump `+N` mayor, rebuild, republicar |
| Defaults viejos en el script pisan el remoto | El `version_code` remoto **baja**; dispositivos actualizados dejan de ver updates | Leer `pubspec.yaml` y el remoto; abortar si `N` no es mayor (el script ya lo hace) |
| SHA-256 no coincide | La app descarga y borra el archivo; error "archivo corrupto" | Recalcular el hash **del archivo subido**, hex minúsculas, y reescribir la config |
| Keystore **debug** | Play Protect avisa "app dañina"; la actualización pide desinstalar | Firmar con la keystore release del perfil (ficha **2.9**); si ya se instaló la debug, desinstalar una vez |
| Varios objetos en Storage | El `apk_url` apunta a un binario viejo; hash distinto al esperado | Dejar **un** objeto actual por app y reescribir `apk_url` |
| APK universal en vez de arm64 | Descarga lenta / instalación pesada | Rebuild con `--target-platform android-arm64` |
| URL privada | `HEAD` 403/404 | Hacer público el objeto o usar URL firmada de larga duración |
| El `PATCH` de la config devuelve 0 filas / el script aborta con «0 filas» | La subida fue bien pero el teléfono no ve versión nueva | Falta la fila seed (filtro no coincide) o la policy de `UPDATE`: ficha **2.19** |
| Publicación perfecta (`HEAD` 200, código mayor) y el teléfono no avisa nunca | El aviso se comprueba sin sesión | Falta `GRANT SELECT … TO anon` + policy: ficha **2.19** |
| Login dice «sin conexión a la nube» solo en el APK | Build sin `--dart-define` | Rebuild con `scripts/build_apk.ps1` (**2.20**) |
| MIME incorrecto o tamaño distinto | El script aborta tras el `HEAD` | Subir con `Content-Type: application/vnd.android.package-archive`; reintentar la subida completa |
| APK enviado por mensajería | «Aplicación no instalada» | Enviar solo el enlace (**2.17**) |
| Enlaces web que abren la app no abren | 404 / selector / dominio `1024` | Ficha **2.18** (`assetlinks.json` + `pm verify-app-links --re-verify`) |

## Enlaces

- `docs/specs/MODULO_ACTUALIZACION.md` — comportamiento en la app
- `scripts/build_apk.ps1` — paso 3 (build con claves públicas inyectadas)
- `scripts/upload_apk.ps1` — automatización de los pasos 4–8
- `docs/CI_CD.md` — cuándo corre el job `publish_apk`
- `docs/VERIFICACION.md` · `docs/RECETA_MENOS_REWORK.md` · `docs/CHECKLIST.md`
- `docs/LECCIONES_APRENDIDAS.md` — fichas **2.6**–**2.9**, **2.13**, **2.14**, **2.17**–**2.20**
