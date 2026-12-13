# Manual por rol — plantilla y origen de las capturas

> **Plantilla.** Se llena en la Fase 7 (cierre), con las capturas que dejó la corrida `T-E2E` (Fase 4E).  
> Fuente del contenido: ficha UX de cada rol (`docs/ACTOR_UX_UI.md` §§C–D) y ficha UI de cada pantalla (§E1).  
> Un manual por rol. Nadie lee un manual de 40 páginas que mezcla lo que hacen tres personas distintas.

## De dónde salen las capturas

**De la corrida de Patrol (`T-E2E`), no de golden tests** (ficha **4.39**).

| | Patrol / `integration_test` | Golden test |
|---|---|---|
| Qué renderiza | la **app real** en el dispositivo | un widget aislado |
| Navegación y datos | reales, contra dev/staging con seed | inexistentes; datos falsos fijos |
| Aspecto | resolución real del dispositivo, con barra de estado | lienzo fijo; sin fuentes reales, el texto sale en cajas |
| Para qué sirve | documentar y recorrer flujos | detectar regresión visual pixel a pixel |

Un golden **no** sirve para un manual: no muestra el estado al que se llega tras hacer algo, que es justo lo que el manual explica.

Si el proyecto no monta Patrol, la alternativa **no** es golden: se captura a mano en el dispositivo (`adb exec-out screencap -p > <archivo>.png`) y se archiva con la misma convención.

## Convención de archivos

```text
docs/manual/capturas/<rol>/NN_<pantalla>.png
```

- `<rol>` tal como aparece en el inventario de roles del Actor UX (no inventar nombres nuevos).
- `NN` = orden del paso en el flujo de **ese** rol (`01`, `02`, …). El manual se arma en ese orden, sin decidir nada.
- `<pantalla>` = nombre de la ficha UI, en minúsculas y con guiones.

Ejemplo: `docs/manual/capturas/operacion/03_detalle-pedido.png`.

Reglas de las capturas:

- Se toman **antes** de retirar Patrol (**2.10**). Si se quita primero, hay que volver a montarlo.
- Datos **sintéticos** del seed: ni un nombre, teléfono o importe de cliente real.
- Una captura por paso que el manual explica. Si un paso no tiene captura, o sobra el paso o falta el recorrido.
- Si el rol no puede abrir una pantalla (matriz `puedeAbrir` = `N`), esa pantalla **no** aparece en su manual.

## Plantilla del manual

### Rol: _(pendiente)_

**Qué hace esta persona:** _(una frase, tomada del «Yo soy / Quiero» de su ficha UX)_  
**Qué necesita tener a mano:** _(credencial, dispositivo, conectividad)_

#### 1. _(Nombre del paso)_

_(Una o dos frases: qué se hace aquí y cómo se sabe que salió bien.)_

![_(pantalla)_](capturas/_(rol)_/01__(pantalla)_.png)

- **Acción principal:** _(el botón primario de la ficha UI)_
- **Si algo falla:** _(el mensaje honesto que verá y qué hacer)_

#### 2. _(Nombre del paso)_

_(idem)_

### Estados que puede ver

| Estado | Qué significa para este rol | Qué hacer |
|---|---|---|
| _(pendiente)_ | _(copy exacto de `CONTRATO_DATOS.md` §C, el de **esta** app)_ | _(pendiente)_ |

El copy tiene que ser **el mismo** que muestra la app. Un manual que llama «en proceso» a lo que la pantalla llama «recibido» genera soporte, no lo evita.

### Preguntas frecuentes de este rol

_(pendiente — sacar de los miedos de la ficha UX y de lo que falló en las pruebas reales)_

## Checklist de cierre del manual

- [ ] Un manual por rol del inventario del Actor UX (ni más ni menos).
- [ ] Cada paso del flujo del rol tiene su captura, en orden.
- [ ] Ninguna captura muestra datos reales de clientes.
- [ ] Ninguna pantalla prohibida por `puedeAbrir` aparece en el manual del rol.
- [ ] El copy de estados coincide 1:1 con la app de ese rol.
- [ ] Las capturas corresponden al **release final** (el que se publicó sin Patrol), no a una versión intermedia.
- [ ] Manual referenciado en `docs/EXPEDIENTE_TECNICO.md` §20.
