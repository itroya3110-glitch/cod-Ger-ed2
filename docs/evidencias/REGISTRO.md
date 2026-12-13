# Registro de evidencias

> **Puerta DONE fail closed:** sin una fila `PASS` aquí, una tarea **no** se marca `DONE`.  
> Controles de la puerta: `docs/RECETA_MENOS_REWORK.md` §Puerta DONE. Comandos: `docs/VERIFICACION.md`.  
> La fila se escribe sola con `scripts/registro.ps1` (ver §Cómo escribir una fila). A mano solo si el paso no es un comando.

**Proyecto:** _(pendiente)_

## Cómo escribir una fila

```powershell
# Ejecuta el comando, captura salida y código de salida, y añade la fila con el commit actual
.\scripts\registro.ps1 -Tarea "T05" -Comando "flutter test"

# Paso manual (smoke en dispositivo, push, offline, update en el teléfono)
.\scripts\registro.ps1 -Tarea "T-OFFLINE" -Manual "Pedido creado sin red; cola visible; sync al volver online" -Entorno "Android físico" -Resultado PASS

# Ruta que no aplica (siempre con motivo)
.\scripts\registro.ps1 -Tarea "T07" -Manual "Sin canal APK directo" -Resultado NA
```

Reglas:

- `PASS` solo con evidencia **observada**. No se escribe una fila por adelantado.
- `FAIL` también se registra: un fallo anotado vale más que un hueco.
- `N/A` exige **motivo** en la misma fila.
- Un paso ejecutado en máquina local y un paso ejecutado en el dispositivo del perfil son filas distintas.
- El smoke de producto se registra con el **dispositivo del perfil**, no con el emulador.

### Leyenda de evidencia (columna Notas, bitácora y informes)

Toda afirmación de «funciona» lleva su nivel; sin marca se asume el más bajo.

| Marca | Significa | ¿Cierra `DONE`? |
|---|---|---|
| ✅ | Probado **de verdad** en el dispositivo del perfil (toque real, flujo real) | sí |
| 🧪 | Solo pruebas automáticas, emulador o simulación (`am start`, `adb shell input`, `curl`) | no, si la puerta exige dispositivo |
| 👤 | **Observado por el dueño** en su dispositivo, no por el agente (el agente no ve el teléfono). Se anota fecha, versión del APK y **qué vio** | **sí, solo en pruebas de dispositivo** (smoke, push, offline, update): equivale a ✅ si el dueño ejecutó la prueba y describió el resultado concreto. **No** cierra evidencia técnica (analyze, tests, rules/RLS, cobertura) |
| ⏳ | Pendiente | no |

Una simulación no es el gesto real: abrir un enlace con `am start` no prueba el toque desde WhatsApp. Anotar lo que **no** se probó («no se probó X») vale tanto como lo que sí.

Un «ya lo probé, funciona» sin detalle **no** vale 👤: la fila lleva lo que se vio («Pendiente de enviar → Registrada al volver la red, APK v11»). Si el dueño solo asiente, la fila queda ⏳ hasta que lo describa.

## Filas

| Fecha | Fase / Tarea | Comando o acción | Resultado | Entorno / dispositivo | Commit / artefacto | Pipeline | Notas |
|---|---|---|---|---|---|---|---|
| _(pendiente)_ | | | | | | | |

<!-- registro:fin — scripts/registro.ps1 inserta las filas nuevas justo encima de esta línea -->

## Filas obligatorias por proyecto

Estas no se cierran con `N/A` salvo que el perfil lo excluya, y el motivo se escribe en la fila:

| Tarea | Qué demuestra la fila | `N/A` válido si |
|---|---|---|
| `T02` | Pipeline verde en el remoto del perfil | nunca (CI es obligatoria) |
| `T-DATOS` | Contrato de datos cerrado antes de maquetar | nunca si hay UI |
| `T-UI` | Fichas de pantalla + matriz `puedeAbrir` | nunca si hay UI |
| `T06` | Flujo crítico punta a punta en el dispositivo del perfil | nunca |
| `T-PUSH` | Push bidireccional en dispositivos físicos | web-only o sin par cliente+ops |
| `T-OFFLINE` | Humo offline con UI honesta | web-only sin uso móvil |
| `T07` | Update instalado en un **segundo** teléfono | sin canal APK directo |

Detalle de cada puerta: `docs/TASKS.md`. Push: `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`. Offline: `docs/OFFLINE.md`. Publicación: `docs/PUBLISH_APK.md`.
