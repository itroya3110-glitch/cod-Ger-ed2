# Pantallas para Stitch — MD pegable

> **Plantilla vacía.** Este documento se pega tal cual en la herramienta de diseño y, en paralelo, es la **fuente de la UI** (flujo MD-first, ruta V1 de `docs/CHECKLIST.md` Fase 2V).  
> **Cada bloque de pantalla debe existir antes como ficha UI en `docs/ACTOR_UX_UI.md` §E1** (tarea `T-UI`).  
> **Este MD no inventa pantallas ni roles.** Si falta una pantalla: se vuelve al Actor UX, no se añade aquí.  
> Formato relleno de ejemplo: `PLANTILLA_EJEMPLO.md`. Cómo usarlo con la herramienta: `COMO_USAR_EN_STITCH.md`.  
> **Puerta DONE:** canónica en `docs/RECETA_MENOS_REWORK.md`. No se copia aquí.  
> Sin nombres de clientes, personas reales ni secretos.

## Producto

| Campo | Valor |
|---|---|
| Producto (nombre genérico) | _(pendiente)_ |
| Apps en alcance | ☐ Cliente · ☐ Operación/ops · ☐ Ambas |
| Plataforma(s) | _(pendiente)_ |
| Roles (los del inventario del Actor UX) | _(pendiente)_ |
| Modos de sesión (no son roles) | _(pendiente)_ |
| Idioma del copy | Español |

## Tema

| Token | Valor | Uso |
|---|---|---|
| Color primario | _(pendiente)_ | Acción primaria, elementos activos |
| Color de superficie / fondo | _(pendiente)_ | Fondo de pantalla y de tarjetas |
| Color de texto principal / secundario | _(pendiente)_ | Jerarquía tipográfica |
| Color de error / peligro | _(pendiente)_ | Errores y acciones destructivas |
| Color de éxito / advertencia | _(pendiente)_ | Estados de dominio |
| Tipografía + escala | _(pendiente — familia, tamaños de título/cuerpo/etiqueta)_ | Jerarquía |
| Radios | _(pendiente — botón / tarjeta / campo)_ | Forma |
| Espaciado base | _(pendiente — p. ej. múltiplos de 4)_ | Ritmo vertical |
| Densidad por app | Cliente: _(pendiente)_ · Ops: _(pendiente)_ | Tamaño de tap y filas |
| Modo | ☐ Claro · ☐ Oscuro · ☐ Ambos |

Los tokens **no** sustituyen la estructura: layout, jerarquía, radios y copy también se especifican por pantalla.

## Reglas para todas las pantallas

- **Un solo** botón primario por pantalla. Secundarios en outline o texto.
- Acción destructiva: estilo de peligro + confirmación siempre.
- Cuatro estados obligatorios con datos: carga, vacío, error, sin permiso.
- Vacíos **honestos**: sin historial falso, sin datos de ejemplo.
- Copy de estados de dominio **1:1** entre apps (mismo texto en cliente y en ops, y en las notificaciones).
- Sin jerga de operación en la app cliente.
- Lo que el rol no puede hacer **se oculta**; ver matriz `puedeAbrir` (`docs/ACTOR_UX_UI.md` §F).
- Sin demos, seeds visibles ni atajos de prueba.
- Nunca mostrar identificadores técnicos como título: usar fecha/hora o un código corto.

## Shell / navegación

| App | Estructura | Destinos visibles por rol |
|---|---|---|
| _(pendiente)_ | _(pendiente — p. ej. N pestañas, barra + tiles)_ | Ver matriz `puedeAbrir` |

---

## Bloques de pantalla

Repetir el bloque **una vez por cada pantalla del flujo UX**, en el orden del flujo. Copiar y pegar tantas veces como pantallas haya.

### Pantalla N — _(pendiente: nombre)_

- **Objetivo (una frase):** _(pendiente)_
- **Rol(es) que la usa(n):** _(pendiente — solo roles del inventario)_
- **App / shell:** _(pendiente)_
- **Cómo se llega:** _(pendiente — entrada visible: pestaña, tile, fila de lista, botón flotante, resultado de una acción)_
- **Contenido y jerarquía:**
  1. Arriba: _(pendiente)_
  2. Centro: _(pendiente)_
  3. Abajo: _(pendiente)_
- **Componentes:** _(pendiente — lista, tarjeta, formulario, pastillas, hoja inferior, indicador)_
- **Densidad:** _(pendiente)_
- **Acción primaria (única):** `_(pendiente — etiqueta exacta)_` → _(pendiente: qué ocurre después)_
- **Acciones secundarias:** _(pendiente — etiqueta exacta y efecto; marcar las destructivas y su confirmación)_
- **Estados:**

  | Estado | Qué se ve | Copy exacto |
  |---|---|---|
  | Carga | _(pendiente — esqueleto o indicador; nunca datos falsos)_ | `_(pendiente)_` |
  | Vacío | _(pendiente — mensaje + CTA opcional)_ | `_(pendiente)_` |
  | Error | _(pendiente — mensaje + forma de reintentar)_ | `_(pendiente)_` |
  | Sin permiso | _(pendiente — normalmente **oculto**; si se muestra, decisión UX anotada)_ | `_(pendiente)_` |

- **Copy exacto en pantalla:** título `_(pendiente)_` · subtítulo `_(pendiente)_` · etiquetas de campo `_(pendiente)_` · mensajes de validación `_(pendiente)_`
- **Estados de dominio visibles:** _(pendiente — mismo texto que en la otra app y en las notificaciones)_
- **Notas anti-deriva:** _(pendiente — qué no debe aparecer aquí)_
- **Ficha UI de origen:** `docs/ACTOR_UX_UI.md` §E1 → _(pendiente: nombre de la ficha)_

---

### Pantalla N+1 — _(pendiente: nombre)_

_(pendiente — copiar el bloque anterior completo.)_

---

## Cierre del MD

- [ ] Toda pantalla del MD tiene ficha UI en `docs/ACTOR_UX_UI.md` §E1.
- [ ] Toda pantalla del flujo UX está en el MD (sin huecos).
- [ ] Ninguna pantalla ni rol inventado en este documento.
- [ ] `Cómo se llega` relleno en todas (una pantalla sin entrada visible es huérfana).
- [ ] Un solo primario por pantalla; destructivos con confirmación.
- [ ] Cuatro estados y copy exacto rellenos en todas.
- [ ] Copy de estados de dominio idéntico entre apps.
- [ ] Sin nombres reales, datos sensibles ni secretos.
- [ ] Coherente con la matriz `puedeAbrir` (`docs/ACTOR_UX_UI.md` §F).
