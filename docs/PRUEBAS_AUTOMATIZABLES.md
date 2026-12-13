# Qué se automatiza y qué se mira con los ojos

> Cierra **K-14**: la puerta DONE dependía casi entera de observación manual.  
> No añade una puerta nueva: reparte los controles que ya existen en `docs/VERIFICACION.md` entre lo que puede comprobar una máquina y lo que no.  
> Regla de oro: **automatizar la lógica, no la percepción.** E2E (Patrol) existe, pero es el **último paso** del proyecto (`T-E2E`) y nunca contra producción (**3.29**, **4.22**).

## Los tres cajones

| Cajón | Qué entra | Coste | Quién lo corre |
|---|---|---|---|
| **A — Test barato** | Lógica pura o con doble: permisos, contrato de datos, estados, cola offline, versionado del update | minutos, corre en CI | `flutter test` |
| **B — Script de auditoría** | Lo que se puede leer del código o de una URL: placeholders, `catch` vacío, demos en producción, rutas sin entrada, `HEAD 200` del APK | segundos | `scripts/auditar_ui.ps1` + `upload_apk.ps1` |
| **C — Ojos y dedos** | Lo que solo existe en el dispositivo: push en background, instalación del update, percepción visual, smoke del dueño | minutos por persona | quien prueba, con fila en REGISTRO |

Si algo del cajón C se puede mover a A o B, se mueve. Lo que queda en C es **irreducible**: no se intenta automatizar con E2E frágil, se hace y se registra. E2E no es un cuarto cajón que sustituya a los otros tres: llega al final, cuando las pantallas ya no se mueven (`RECETA_MENOS_REWORK.md` §T-E2E).

---

## Cajón A — Tests baratos que sustituyen observación

Seis tests. Ninguno necesita dispositivo ni nube real. Son los que hay que crear en T05/T06 (control 2 de la puerta DONE).

### A1 · Permisos por rol (sustituye "recorrer la app con cada rol")

Prueba la **decisión**, no la pantalla: para cada rol y cada acción del contrato de datos (§D), el resultado esperado es permitir o denegar. Incluye siempre casos negativos.

```dart
test('el rol solicitante no puede cambiar el estado', () {
  expect(puedeCambiarEstado(rol: Rol.solicitante, estado: Estado.pendiente), isFalse);
  expect(puedeCambiarEstado(rol: Rol.revisor, estado: Estado.pendiente), isTrue);
});
```

Complemento en la nube: pruebas positivas y negativas de rules/RLS contra el **proyecto de dev** (Fase 2D). Las rules son la barrera real; el test de Dart evita que la UI ofrezca lo que el backend va a rechazar.

### A2 · Contrato de datos, ida y vuelta (sustituye "los datos se ven bien")

Serializar → deserializar → comparar. Atrapa el campo renombrado, la fecha con zona equivocada y el importe redondeado mal, que es lo que obliga a reescribir pantallas.

```dart
test('el pedido sobrevive al viaje de ida y vuelta', () {
  final original = Pedido.ejemplo();
  expect(Pedido.desdeMapa(original.aMapa()), equals(original));
});
```

Incluir un caso con campos nulos y otro con el documento que llega **incompleto** desde el backend.

### A3 · Transiciones de estado (sustituye "probar el flujo a mano varias veces")

Tabla de `estado actual + acción → estado esperado` tomada de `CONTRATO_DATOS.md` §C, incluidas las transiciones **prohibidas**.

```dart
test('no se puede entregar un pedido cancelado', () {
  expect(() => transicion(Estado.cancelado, Accion.entregar), throwsStateError);
});
```

### A4 · Cola offline (sustituye buena parte de T-OFFLINE)

Con un doble de red que falla a voluntad, sin backend real. Prueba los cuatro candados de `docs/ARQUITECTURA_OFFLINE.md`:

```dart
test('sin red el pedido queda pendiente y no se duplica al reconectar', () async {
  red.caida = true;
  await repo.guardar('ordenes', pedido.id, pedido.aMapa());
  expect(repo.pendientes, hasLength(1));       // candado B: 1 fila en outbox

  await repo.guardar('ordenes', pedido.id, pedido.aMapa());  // mismo client_id
  expect(repo.pendientes, hasLength(1));       // replace, no insert (sigue 1)

  red.caida = false;
  await repo.drenarCola();
  expect(repo.pendientes, isEmpty);
  expect(backend.recibidos, hasLength(1));     // candado A+D: 1 doc, mismo id
});

test('un pull vacio por error no borra la cache local', () async {
  await cache.persistir('articulos', catalogo);   // 20 artículos
  red.devuelveVacioPorError = true;                // get() falla → null, no []
  await cache.hidratarDesdeNube('articulos');
  expect(cache.listar('articulos'), hasLength(20));  // 3.28: no se pisó
});
```

Casos que costaron caro y no pueden faltar: **un pull vacío no borra nada local** (**3.28**), cabecera + líneas en un solo intento (**3.27**), y un update de menor rango **no** baja un estado avanzado (merge, **3.30**). Construcción completa y checklist fail-closed: `docs/ARQUITECTURA_OFFLINE.md`.

### A5 · Versionado del auto-update (sustituye probar el update por tanteo)

Comparación de `versionCode` y verificación de hash, que es pura aritmética y string:

```dart
test('no ofrece update si el remoto no es mayor', () {
  expect(hayUpdate(local: 42, remoto: 42), isFalse);
  expect(hayUpdate(local: 42, remoto: 41), isFalse);
  expect(hayUpdate(local: 42, remoto: 43), isTrue);
});

test('si el sha no coincide, no instala', () {
  expect(aceptaDescarga(shaEsperado: 'abc', shaReal: 'abd'), isFalse);
});
```

Queda en el cajón C **solo** la instalación real en un segundo teléfono.

### A6 · Payload de push (sustituye "probar hasta que llegue")

La construcción del mensaje se prueba sin enviar nada: para cada cambio de estado, el título y el cuerpo deben usar el **copy del contrato** (§C) de la app destinataria, y el destinatario debe ser el token correcto.

```dart
test('el aviso al cliente usa el copy del cliente, no el de ops', () {
  final msg = construirAviso(estado: Estado.enProceso, destino: App.cliente);
  expect(msg.cuerpo, contains('Recibido'));   // copy del cliente
  expect(msg.cuerpo, isNot(contains('Pendiente')));  // jerga de ops
});
```

La entrega real en background sigue en el cajón C.

---

## Cajón B — Auditoría por script

`scripts/auditar_ui.ps1` revisa el código fuente y falla (exit 1) si encuentra algo bloqueante:

| Comprobación | Antes era | Bloquea |
|---|---|---|
| `onPressed`/`onTap` vacío | revisión visual pantalla por pantalla | sí |
| `catch` vacío | se descubría al depurar un fallo mudo | sí |
| Placeholders (`próximamente`, `TODO`, `FIXME`, `coming soon`) en UI | inventario manual | sí |
| Datos de ejemplo (`SampleData`, `mockData`, `dummy`, `fake`) fuera de tests | "cero placeholders" a ojo | sí |
| Color, tamaño de texto o radio **cableado** fuera del archivo de tema | comparar pantallas a ojo buscando incoherencias | sí (regla `23`) |
| `.order('col')` sin `ascending` (default descendente en postgrest Dart) | mirar a ojo si la lista sale de n a 1 | sí (ficha **3.35**) |
| Total de la bitácora desfasado de las filas, o minutos distintos de Inicio–Fin | recalcular a mano | sí (`scripts/bitacora_totales.ps1`) |
| Rutas declaradas sin entrada de navegación | recorrer la app buscando huérfanas | aviso |
| `print(` en código de producción | nadie lo miraba | aviso |

Se corre antes de Converge. No sustituye la auditoría visual (`docs/AUDITORIA_VISUAL.md`), le quita el trabajo mecánico.

Del lado del artefacto, `scripts/upload_apk.ps1` ya comprueba solo el `versionCode` mayor, el SHA-256 y el `HEAD 200`: eso también salió del cajón C.

---

## Cajón C — Lo que no se automatiza (y no se intenta)

| Control | Por qué se queda | Cómo se registra |
|---|---|---|
| Push real llegando con la app en background | depende del SO, la batería y el canal real; un test verde aquí miente | `-Manual` + PASS, dos teléfonos |
| Instalar el update en un **segundo** dispositivo | el que compiló no prueba nada (**2.8**) | `-Manual` + PASS |
| Smoke del flujo crítico por el dueño | es aceptación, no verificación técnica | `-Manual` + PASS |
| Percepción visual: jerarquía, densidad, que "se vea bien" | ningún test lee esto | `docs/AUDITORIA_VISUAL.md` |
| Comportamiento real sin cobertura (ascensor, sótano, datos móviles) | no se simula con honestidad | `-Manual` + PASS |

Para estos, lo que se automatiza es el **recordatorio y la fila**, no la observación: `scripts/registro.ps1 -Manual "<qué se observó>" -Resultado PASS`.

---

## Efecto en la puerta DONE

No cambian los controles de `docs/RECETA_MENOS_REWORK.md`; cambia quién los ejecuta:

- Control 2 (tests del núcleo) ahora tiene contenido definido: **A1–A6** según lo que toque la tarea.
- Controles 5 y 6 (contrato y ficha UI) se apoyan en **A2** y en el cajón **B**.
- Controles 7 y 8 (push y offline) se parten: la lógica va a **A4**/**A6**, la entrega real sigue en **C**.
- Control 9 (artefacto publicado) es del cajón **B** salvo la instalación en el segundo teléfono.

Regla para no inflar esto: **no se escribe un test por widget**. Si un test no sustituye una observación manual concreta de esta tabla, no se escribe.

---

## Proyecto completo: toda función de negocio con test

A1–A6 cubren el **núcleo** del flujo crítico: es el mínimo de demo y de piloto. En **proyecto completo** el listón sube y se hace medible: *toda función de dominio nueva o modificada sale de la tarea con test*.

### Qué cuenta como función de dominio

| Sí necesita test | No necesita test |
|---|---|
| Decide (`puedeAbrir`, `puedeCambiarEstado`, autorización) | Construye widgets / layout |
| Calcula (totales, impuestos, distancias, plazos) | Getters y campos sin lógica |
| Valida (formato, obligatorios, rangos, duplicados) | Inyección de dependencias y registro de rutas |
| Transforma (`aMapa` / `desdeMapa`, DTO ↔ modelo, formateo con reglas) | Llamadas que solo delegan sin decidir nada |
| Coordina el estado (transiciones, cola, reintentos, sync) | Constantes, temas, tokens |

Si una función de la columna izquierda vive dentro de un widget, no es que no necesite test: **está en el sitio equivocado**. Se extrae a la capa de dominio y entonces se prueba. Ese es el motivo real por el que "probar cada función" suele doler: la lógica está enterrada en la UI.

### Cómo se mide (esto es lo que da la evidencia)

```powershell
.\scripts\cobertura.ps1                       # umbral 90% sobre la capa de dominio
.\scripts\cobertura.ps1 -Umbral 95 -Rutas lib/dominio,lib/aplicacion
.\scripts\cobertura.ps1 -Registrar -Tarea T06 # además escribe la fila en REGISTRO
```

El script corre los tests con cobertura, **descarta la UI** y mide solo las rutas de dominio del perfil. Falla (exit 1) si el porcentaje baja del umbral **o si algún archivo de dominio está al 0%**, e imprime archivo por archivo las líneas sin cubrir: esa lista *es* el inventario de funciones sin probar. Exit 2 significa mal configurado (rutas que no existen o lógica sin separar de la UI), y no cuenta como PASS.

Se mide por líneas porque `lcov` de Flutter no emite registros por función; una función sin ningún test aparece como un bloque entero sin cubrir, que es lo que interesa ver.

### Umbral por tipo de proyecto

| Perfil | Exigencia | Dónde se declara |
|---|---|---|
| Demo / piloto de un día | A1–A6 del flujo crítico; cobertura informativa | `MODO_DEMO.md` |
| **Proyecto completo** | A1–A6 **+** cobertura de dominio ≥ umbral, 0 archivos sin test | `PROJECT_PROFILE.md` (Decisiones) |

El umbral por defecto es **90%**. Subirlo a 100 invita a escribir tests de relleno para tapar el hueco; bajarlo de 85 deja pasar reglas enteras sin probar.

### Capturas de los manuales: Patrol, no golden

Los *golden tests* no son la fuente de las capturas del manual: renderizan un widget aislado, con datos falsos, sin navegación y sin fuentes reales. Las capturas salen de la corrida `T-E2E` con Patrol, que conduce la app real en el dispositivo (**4.39**). Convención de archivos y plantilla: `docs/manual/MANUAL_POR_ROL.md`.

### Por qué esto no infla la suite

La regla anti-inflado sigue en pie y no se contradice con lo anterior: se exige test de **lo que decide**, no de cada símbolo del proyecto. Un test por regla de negocio con sus casos negativos, no un test por getter ni por widget. Si la cobertura obliga a probar código que no decide nada, el problema es que ese código está en la capa de dominio sin serlo: se mueve.
