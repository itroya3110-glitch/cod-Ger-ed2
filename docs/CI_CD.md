# CI / CD — Código Germinación

CI **obligatoria** en el remoto del perfil. Se marca **uno**:

- [ ] GitHub Actions → `.github/workflows/ci.yml`
- [ ] GitLab CI → copiar `.gitlab-ci.yml.example` a `.gitlab-ci.yml`

Tarea del backlog: **T02** (`docs/TASKS.md`). Puerta DONE: `docs/RECETA_MENOS_REWORK.md` (canónica, no se copia aquí).

Remoto del perfil: _(pendiente)_ · Rama por defecto: _(pendiente: `main` / `master` / otra)_

## Jobs mínimos

| Job | Comando | Cuándo corre | Bloquea merge |
|---|---|---|---|
| `format` | `dart format --output=none --set-exit-if-changed .` | PR/MR + rama por defecto | **Sí** |
| `analyze` | `flutter analyze` | PR/MR + rama por defecto | **Sí** |
| `test` | `flutter test` | PR/MR + rama por defecto | **Sí** (desde la rebanada) |
| `build_apk` | `flutter build apk --release --target-platform android-arm64` (comprueba que compila; si ese APK se va a **distribuir**, construirlo con `scripts/build_apk.ps1` para llevar las claves públicas, ficha **2.20**) | **Solo** rama por defecto (+ manual) | No |
| `publish_apk` | `scripts/upload_apk.ps1` | Manual, al cerrar rebanada/módulo | No |

`build` no corre en cada PR/MR: cuesta minutos y no atrapa errores que `analyze` + `test` no atrapen antes.

Si el stack no es Flutter, sustituir los comandos por los equivalentes del `PROJECT_PROFILE` **y** reflejarlos igual en `docs/VERIFICACION.md`.

## Regla de oro: CI = VERIFICACION

Los comandos de la CI deben ser **idénticos** (mismo binario, mismos flags) a los de `docs/VERIFICACION.md`.

- Si divergen, **la CI miente**: verde en el pipeline y rojo en la máquina (o al revés).
- Cambiar un comando = cambiarlo en los **dos** sitios en el mismo commit.
- No añadir flags "para que pase" (`--no-fatal-infos`, `|| true`, `continue-on-error`) sin registrarlo en `docs/DEUDA_CODIGO_GERMINACION.md`.

## CD (opcional y manual)

| Destino | Disparo | Nota |
|---|---|---|
| APK directo | Manual (`workflow_dispatch` / `when: manual`) | Publicación real: `docs/PUBLISH_APK.md` + `scripts/upload_apk.ps1` |
| Web / hosting | Manual o tag | Staging antes que producción |
| Backend / functions | Manual con aprobación | Nunca automático a producción |

El despliegue automático a producción **no** es parte del molde. Se decide por proyecto y se anota en el perfil.

## Secretos

- Los secretos viven en las **variables del remoto** (GitHub: *Settings → Secrets and variables → Actions*; GitLab: *Settings → CI/CD → Variables*, marcadas `Masked` y `Protected`).
- En local, en `.env` **fuera** del repo. Ver `docs/SEGURIDAD.md`.
- **Nunca** en el YAML, ni en logs, ni en el historial de Git.

| Secreto típico | Para qué | Marcar |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | Keystore **release** (nunca debug) | _(pendiente)_ |
| `ANDROID_KEYSTORE_PASSWORD` / `KEY_ALIAS` / `KEY_PASSWORD` | Firma del APK | _(pendiente)_ |
| `FIREBASE_TOKEN` o `GOOGLE_APPLICATION_CREDENTIALS` | Storage + Remote Config | _(pendiente)_ |
| `SUPABASE_URL` / `SUPABASE_SERVICE_ROLE_KEY` | Storage + tabla `app_config` | _(pendiente)_ |

Regla: si un job necesita un secreto que no está configurado, **falla con mensaje claro**; no continúa "en modo demo".

## Cuándo se publica APK (política del kit)

La publicación **no** es "tras cada tarea". Se publica:

1. Al **cerrar una rebanada o un módulo**, agrupando en **un solo publish** todas las tareas del turno.
2. Cuando se **pide prueba en el teléfono**.

Sigue siendo **fail closed**: anunciar "listo para probar en el teléfono" sin haber publicado es incumplimiento. El APK que queda solo en `build/` no cuenta. Runbook: `docs/PUBLISH_APK.md`.

## Qué hacer cuando el pipeline falla

1. **Leer el job que falló**, no el resumen. Buscar la primera línea roja, no la última.
2. **Reproducir en local con el mismo comando** de la tabla de arriba (copiado tal cual, sin adaptarlo).
3. Arreglar la causa. Si es `format`, correr `dart format .` y commitear.
4. Volver a correr el comando en local **antes** de volver a empujar.
5. Si falla solo en CI y no en local: comparar versión del SDK, caché y variables. Anotar la diferencia.
6. **Prohibido** desactivar el job, comentarlo, ponerle `allow_failure` o marcar el PR/MR como excepción para pasar la puerta.
7. Si el fallo es un patrón nuevo → ficha en `docs/LECCIONES_APRENDIDAS.md` (regla `13`).

## Evidencia

Pipeline verde con **URL del pipeline** en la fila PASS de `docs/evidencias/REGISTRO.md`. Sin esa fila no hay DONE (`docs/RECETA_MENOS_REWORK.md`).

## Enlaces

- `docs/VERIFICACION.md` — comandos exactos (fuente de la tabla de jobs)
- `docs/RECETA_MENOS_REWORK.md` — orden canónico + puerta DONE
- `docs/TASKS.md` — T02 CI, T07 auto-update
- `docs/PUBLISH_APK.md` · `scripts/upload_apk.ps1` — publicación de APK
- `docs/specs/MODULO_ACTUALIZACION.md` — módulo de auto-update en la app
- `docs/SEGURIDAD.md` — manejo de secretos
- `docs/CHECKLIST.md` — Fase 3 (CI verde)
