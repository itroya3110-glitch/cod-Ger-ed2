# Diagnóstico por logs

> Regla: `.cursor/rules/22-logs-primero.mdc`. Ante un error, **primero el log**, después el código.  
> Evidencia del arreglo: `scripts/registro.ps1` con el mismo comando que fallaba.

## Método (5 minutos, no más)

1. **Reproducir** con un comando exacto y guardarlo. Si no se puede reproducir, el primer trabajo es conseguir reproducirlo.
2. **Capturar** la salida completa a un archivo, no un recorte del chat.
3. **Buscar el primer error real.** Los siguientes suelen ser consecuencia. Empezar por el último de la lista es la forma más común de perder una hora.
4. **Separar ruido de causa:** avisos de dependencias, `deprecated` y logs de terceros no son el fallo salvo que la línea del error los nombre.
5. **Enunciar la causa en una frase.** Si no sale, falta información: añadir un log temporal en el punto exacto (entrada de la función, valor del dato, resultado de la llamada) y repetir.
6. **Un arreglo por vez**, volver a ejecutar, y quitar los logs temporales que se añadieron.

Si tras dos vueltas el log no dice nada nuevo, el problema está en otra capa: subir un nivel (de UI a repositorio, de cliente a backend, de app a permisos).

## Comandos por stack

Rellenar con los del `PROJECT_PROFILE`. Ejemplos de referencia (Flutter + Firebase/Supabase):

| Capa | Comando | Qué buscar |
|---|---|---|
| Análisis estático | `flutter analyze` | el **primer** error, con archivo y línea |
| App en ejecución | `flutter run -v` | excepción + stack trace del frame propio, no del framework |
| Android (sistema) | `adb logcat` | `FATAL EXCEPTION`, `ANR`, permisos denegados |
| Android (solo la app) | `adb logcat --pid $(adb shell pidof -s <applicationId>)` | el crash sin ruido del sistema |
| Instalación de APK | `adb install -r <apk>` | `INSTALL_FAILED_*` (firma, versión, espacio) |
| Tests | `flutter test -r expanded` | primer test rojo y su `expected/actual` |
| Cloud Functions | `gcloud functions logs read <fn> --gen2 --region=<region> --limit=50` | `PERMISSION_DENIED`, excepciones del handler |
| Firestore rules | panel de Firebase del proyecto de **dev** (Firestore → Reglas → monitor de uso) + el `permission-denied` completo del cliente | regla que deniega y por qué |
| Supabase | logs del panel / `supabase functions logs <fn>` | error SQL, RLS que bloquea |
| CI | log del job en GitHub Actions o GitLab CI | comando exacto que falló (¿coincide con `VERIFICACION.md`?) |
| Auto-update | respuesta de Remote Config / `app_config` + `HEAD` de `apk_url` | `version_code` real, `sha256`, código HTTP |

## Trampas frecuentes

| Trampa | Qué pasa realmente |
|---|---|
| "No llega el push" y se toca el cliente | el fallo suele estar en la Function o en el IAM de la cuenta de servicio (**3.33**, **4.37**). Logs del backend primero. |
| `try/catch` vacío | el error existió y se tiró a la basura. Un `catch` que no registra nada convierte un bug de 5 minutos en uno de 3 horas. |
| Solo falla en CI | casi siempre el comando local no es el mismo. Comparar contra `docs/VERIFICACION.md` carácter por carácter. |
| El log está limpio y aun así falla | se está mirando el proceso equivocado (otro dispositivo, otro proyecto, otra rama). Verificar identidad antes que lógica. |
| Cascada de 40 errores de compilación | arreglar el primero y recompilar; normalmente desaparecen 39. |
| El error cambia cada vez | hay concurrencia o estado sucio: limpiar (`flutter clean`), reinstalar y reproducir antes de teorizar. |

## Al cerrar

- El arreglo se verifica repitiendo **el comando que fallaba**, no uno parecido.
- Fila en `docs/evidencias/REGISTRO.md`.
- Si el fallo fue un patrón nuevo (no un descuido puntual): ficha en `docs/LECCIONES_APRENDIDAS.md` (regla `13`).
