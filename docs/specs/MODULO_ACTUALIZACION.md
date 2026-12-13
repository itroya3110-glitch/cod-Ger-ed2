# Spec — Módulo de auto-actualización (APK directo)

> **Obligatorio** si el perfil reparte Android por APK **fuera de Play**.
> **No-op en iOS.** **No usar** si el canal es Google Play (la tienda ya actualiza).
> Si no hay canal APK: `N/A — sin APK directo` en `docs/CHECKLIST.md` y `docs/evidencias/REGISTRO.md`.
> Tarea: **T07** (`docs/TASKS.md`). Publicación: `docs/PUBLISH_APK.md`. Fichas **2.6**–**2.9**, **2.13**, **2.14**, **2.19**, **2.20**.

## Objetivo

Que el dueño del teléfono reciba la versión nueva sin que nadie le pase un archivo a mano, y que una versión corrupta **nunca** se instale.

## Fuente de verdad

| Dato | Local | Remoto | Regla |
|---|---|---|---|
| Versión | `PackageInfo.buildNumber` (**`versionCode` entero**) | `version_code` | Ofrecer update **solo** si `remoto > local` |
| Semver | `PackageInfo.version` | `latest_version` | Se usa **solo** si `version_code` remoto es `null` |
| Binario | — | `apk_url` | URL pública, HEAD 200 |
| Integridad | hash del archivo descargado | `sha256` (hex minúsculas) | Si el remoto no está vacío y no coincide → borrar y no instalar |
| Aviso | — | `changelog` | Texto en español, 1–2 líneas |

Backend: Firebase Remote Config **o** tabla `app_config` de Supabase (`docs/database/STACK_DB.md`). Marcar cuál: _(pendiente)_

Comparar strings de semver como fuente principal es un error: `1.10.0` < `1.9.0` en orden alfabético. El entero manda.

## Config remota en Supabase (la tabla `app_config` nace bien o el aviso nunca llega)

> Solo ruta D2. En Firebase, Remote Config se lee sin sesión por diseño. Ficha **2.19**.

La app comprueba el update **al arrancar, antes del login** (cliente `anon`) y quien publica escribe con otro rol. Si la migración de la tabla no cubre ambos casos, la publicación sale «perfecta» y el teléfono no avisa jamás (en release el `catch` del guardián no deja traza). La **misma migración** que crea la tabla debe incluir:

| Qué | Para quién | Sin esto |
|---|---|---|
| `GRANT SELECT` sobre la tabla | `anon` (y `authenticated`) | `401 permission denied for table …` (no es 403: despista hacia la clave) |
| Policy `FOR SELECT` | `anon`, `authenticated` | 200 con **0 filas** |
| Policy `FOR UPDATE` | el rol que publica (`es_admin()` o `service_role`) | `PATCH` 200 con **0 filas**: no escribe y no avisa |
| Fila seed de config (`version_code` inicial, `apk_url`, `sha256`, `changelog`) | — | el filtro del `PATCH` no coincide: 0 filas |

No expone nada sensible: la `apk_url` ya es pública. El script de publicación comprueba las tres cosas (`PATCH` devuelve la fila, relectura del `version_code`, lectura como `anon`) y aborta con la causa escrita.

## Cuándo comprueba

- [ ] Al **arrancar** la app (tras resolver sesión, sin bloquear el primer render).
- [ ] Al **volver a foreground** (`resumed`), con un mínimo entre comprobaciones: _(pendiente: p. ej. 6 h)_.
- [ ] Manual desde Ajustes → "Buscar actualizaciones" _(opcional)_.

## Descarga e instalación

- Descarga en **segundo plano**, con progreso visible; la UI sigue usable.
- Si falla la red: la app **sigue funcionando** con la versión instalada. Mensaje honesto, sin reintento infinito.
- Watchdog ~12–20 s por fase; nunca una pantalla bloqueante sin salida (ficha **2.8**).
- Tras descargar: calcular SHA-256 en **hex minúsculas** y comparar con el remoto.
  - Coincide → instalar.
  - No coincide (y el remoto no está vacío) → **borrar el archivo**, **no instalar**, error en español: "La descarga no es válida. Intenta de nuevo más tarde."
  - Remoto vacío → instalar, pero anotarlo como deuda en `docs/DEUDA_CODIGO_GERMINACION.md`.
- Instalación por `ACTION_VIEW` + FileProvider como vía principal.

## Permisos

- `REQUEST_INSTALL_PACKAGES` en el manifiesto.
- Comprobar `canRequestPackageInstalls()` **antes** de descargar; si es `false`, llevar a "Instalar apps desconocidas" con texto en español.
- El permiso es **por app y por dispositivo**: un teléfono nuevo lo pide otra vez.
- Firma: misma keystore **release** siempre. Keystore debug o cambio de firma → Play Protect y update fallido (ficha **2.9**).

## Given / When / Then

| # | Given | When | Then |
|---|---|---|---|
| 1 | `version_code` remoto > local | La app arranca | Aparece el diálogo de update con el `changelog` |
| 2 | `version_code` remoto = local | La app arranca | No aparece nada; la app entra normal |
| 3 | `version_code` remoto < local | La app arranca | No aparece nada; no se "degrada" la versión |
| 4 | Hay update | El usuario acepta | Descarga en background con progreso; la UI sigue usable |
| 5 | Descarga completa | El hash coincide con `sha256` | Se lanza el instalador del sistema |
| 6 | Descarga completa | El hash **no** coincide | Se borra el archivo, no se instala, error en español |
| 7 | Sin permiso de orígenes desconocidos | El usuario acepta el update | Se pide el permiso antes de descargar; al concederlo, continúa |
| 8 | Sin red | La app arranca | La app funciona con la versión actual; sin diálogo ni error bloqueante |
| 9 | Plataforma iOS | La app arranca | No-op: el módulo no hace nada |

## Matriz `Caso | Esperado`

| Caso | Esperado |
|---|---|
| `version_code` remoto `null` y `latest_version` mayor | Se usa el semver como respaldo |
| `version_code` remoto `null` y `latest_version` `null` | No se ofrece update; log interno, sin error al usuario |
| `apk_url` da 403/404 | Error honesto; la app sigue usable; no se reintenta en bucle |
| `sha256` remoto vacío | Se instala sin verificar (deuda registrada) |
| Descarga interrumpida a mitad | Archivo parcial borrado; se puede reintentar |
| Usuario rechaza el update | Se respeta hasta la próxima comprobación; no se insiste en cada pantalla |
| Update obligatorio _(si el perfil lo define)_ | Pantalla bloqueante **solo** con esa decisión escrita en el perfil |
| Segundo dispositivo, permiso no concedido | Se pide el permiso; no "se cuelga" (ficha **2.8**) |
| APK firmado con keystore distinta | Instalación rechazada; documentar desinstalación única |

## Criterios de prueba (DoD T07)

- [ ] Probado en un **segundo dispositivo**, no solo en el que compiló. Es ahí donde aparecen permisos y firma.
- [ ] Update aceptado y aplicado: la app reabre con el `versionCode` nuevo.
- [ ] Caso hash inválido probado a propósito (config remota con hash falso) → no instala.
- [ ] Modo avión al arrancar → la app funciona.
- [ ] Tests del núcleo: comparación de versiones (`remoto > local`, iguales, remoto menor, `null`) y verificación de hash.
- [ ] Publicación hecha según `docs/PUBLISH_APK.md`, con `HEAD` 200.
- [ ] Supabase: `app_config` con `GRANT`/policy de `SELECT` para `anon` y de `UPDATE` para quien publica, y fila seed (verificado por `upload_apk.ps1`: `PATCH` devuelve la fila + lectura anónima OK).
- [ ] APK construido con `scripts/build_apk.ps1` (claves públicas inyectadas); el arranque **sin** ellas muestra un aviso explícito en español, no un fallo mudo.
- [ ] **Fila PASS en `docs/evidencias/REGISTRO.md`.** Sin ella no hay DONE (`docs/RECETA_MENOS_REWORK.md`).

## Fuera de alcance

- Actualización parcial / delta.
- Rollback automático a una versión anterior.
- Distribución por Google Play (canal distinto; este módulo se apaga).
