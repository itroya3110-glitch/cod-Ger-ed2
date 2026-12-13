# Auditoría de navegación por rol

Comprueba que cada ruta declarada en el código sea **alcanzable** por algún rol desde una entrada visible.

> Fuente: matriz `puedeAbrir` de `docs/ACTOR_UX_UI.md` (§F) + campo `Cómo se llega` de cada ficha UI (§E1).  
> Complemento por pantalla: `docs/AUDITORIA_VISUAL.md`. Puerta `DONE`: `docs/RECETA_MENOS_REWORK.md`.

## Regla central

1. **Toda ruta declarada tiene una entrada visible** para al menos un rol (tab, tile, fila de lista, FAB, botón de detalle).
2. **Lo que un rol no puede hacer se oculta.** No se muestra deshabilitado sin explicación ni con “próximamente”.
3. **Ninguna pantalla se alcanza solo por deep link accidental.** Si la única forma de llegar es escribir la ruta a mano, la pantalla está huérfana.
4. Si la ruta debe existir sin entrada (callback, enlace externo, notificación push), se declara aquí como **entrada intencional** con su origen.

## Método

1. Listar **todas** las rutas del router del proyecto.
2. Para cada ruta: identificar su pantalla y su ficha UI.
3. Entrar con el **login de cada rol** y buscar la entrada visible. No usar atajos de desarrollo.
4. Cruzar con la matriz `puedeAbrir`: lo que dice `N` no debe verse.
5. Anotar el estado. Toda ruta `huérfana` o `fuera de matriz` bloquea el cierre del módulo.

## Registro de rutas

| Ruta | Pantalla | Rol | Entrada visible (dónde) | ¿En la matriz `puedeAbrir`? | Estado |
|---|---|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | sí / no | OK |
| | | | | | |
| | | | | | |

**Estados posibles**

| Estado | Significado | Acción |
|---|---|---|
| `OK` | Entrada visible + coincide con la matriz | Ninguna |
| `Huérfana` | Sin entrada visible para ningún rol | Añadir entrada **o** borrar la ruta |
| `Fuera de matriz` | La ruta existe pero la pantalla no está en `puedeAbrir` | Actualizar la matriz (vía Actor UX) o borrar la ruta |
| `Fuga` | Un rol con `N` puede llegar | Ocultar la entrada **y** cubrirlo con regla/RLS |
| `Intencional` | Sin entrada de UI a propósito (push, enlace externo, callback) | Documentar el origen en la fila |

Una `Fuga` no se cierra ocultando el botón: también debe negarlo la autorización (`docs/SEGURIDAD.md`).

## Pantallas huérfanas detectadas

| Ruta / pantalla | Cómo se detectó | Resolución elegida | Fecha | Nota |
|---|---|---|---|---|
| _(pendiente)_ | revisión de router / auditoría visual | añadir entrada / borrar ruta | _(pendiente)_ | _(pendiente)_ |
| | | | | |

**Cómo se resuelve**

- **Añadir entrada:** la pantalla tiene valor → se actualiza la ficha UI (`Cómo se llega`) y la matriz `puedeAbrir`. Si la pantalla no la nombró el Actor UX, primero se vuelve al Actor UX (handoff 1:1).
- **Borrar la ruta:** la pantalla no tiene dueño ni rol → se elimina la ruta y su widget. No se deja “por si acaso”.

No existe una tercera opción “dejarla escondida”.

## Checklist de cierre

- [ ] Todas las rutas del router están en la tabla.
- [ ] Cero filas en estado `Huérfana`, `Fuera de matriz` o `Fuga`.
- [ ] Cada fila `Intencional` tiene su origen documentado.
- [ ] Shell filtrado por rol: los destinos visibles coinciden con `puedeAbrir`.
- [ ] Lo no permitido está oculto, no deshabilitado sin decisión UX.
- [ ] Rutas nuevas del módulo añadidas antes de `CG.converge`.
- [ ] Fila PASS en `docs/evidencias/REGISTRO.md`.

## Alimenta el manual por rol

Esta tabla es el **índice del manual por rol**: cada fila `OK` se convierte en un paso del manual (“cómo llegar a…”) con su captura de `docs/AUDITORIA_VISUAL.md`. Si una ruta no aparece aquí, no aparece en el manual.
