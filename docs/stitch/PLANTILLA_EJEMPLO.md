# Ejemplo de formato — 2 pantallas

> **Esto es un ejemplo de FORMATO, no contenido para copiar.** El dominio ("Solicitudes"), los roles y el copy son inventados y neutros.  
> Tu MD real se escribe en `PANTALLAS_PARA_STITCH.md`, a partir de las fichas UI de `docs/ACTOR_UX_UI.md` §E1.  
> Copia la **estructura** de los bloques. No copies las pantallas, los roles ni los textos.

## Producto (ejemplo)

| Campo | Valor |
|---|---|
| Producto | Solicitudes (dominio genérico de ejemplo) |
| Apps en alcance | Cliente (solicitante) + Operación (revisor) |
| Plataforma | Móvil |
| Roles | `solicitante`, `revisor` |
| Modos de sesión (no roles) | invitado |
| Idioma del copy | Español |

## Tema (ejemplo)

| Token | Valor |
|---|---|
| Primario | Azul medio |
| Superficie / fondo | Gris muy claro |
| Texto principal / secundario | Casi negro / gris medio |
| Error | Rojo |
| Éxito / advertencia | Verde / ámbar |
| Tipografía | Sans; título 20, cuerpo 14, etiqueta 12 |
| Radios | Botón 8 · Tarjeta 12 · Campo 8 |
| Espaciado base | Múltiplos de 4 |
| Densidad | Cliente: cómoda · Ops: media-alta |
| Modo | Claro |

**Estados de dominio (copy 1:1 entre apps):** `enviada` → “Enviada” · `en_revision` → “En revisión” · `aprobada` → “Aprobada” · `rechazada` → “Rechazada”.

---

## Pantalla 1 — Mis solicitudes (lista)

- **Objetivo:** que el solicitante vea el estado de sus solicitudes sin preguntar por otro canal.
- **Rol(es):** `solicitante`
- **App / shell:** Cliente · primera pestaña
- **Cómo se llega:** pestaña "Solicitudes" del shell; es la pantalla de inicio tras iniciar sesión.
- **Contenido y jerarquía:**
  1. Arriba: título "Mis solicitudes" + pastillas de filtro (Todas · En revisión · Cerradas).
  2. Centro: lista de tarjetas. Cada tarjeta: fecha y hora como título, asunto en una línea, pastilla de estado a la derecha, código corto en secundario.
  3. Abajo: botón flotante de la acción primaria.
- **Componentes:** lista de tarjetas, pastillas de filtro, pastilla de estado, botón flotante.
- **Densidad:** cómoda, filas de tap amplio.
- **Acción primaria (única):** `Nueva solicitud` → abre el formulario de creación.
- **Acciones secundarias:** tocar una tarjeta → abre el detalle. Filtros por pastilla (no son acciones de negocio).
- **Estados:**

  | Estado | Qué se ve | Copy exacto |
  |---|---|---|
  | Carga | 3 tarjetas esqueleto, sin texto de relleno | — |
  | Vacío | Icono + mensaje + CTA | `Aún no tienes solicitudes.` / botón `Nueva solicitud` |
  | Error | Mensaje + reintentar | `No pudimos cargar tus solicitudes.` / botón `Reintentar` |
  | Sin permiso | Oculto: el rol sin acceso no ve la pestaña | — |

- **Copy exacto:** título `Mis solicitudes` · filtros `Todas` / `En revisión` / `Cerradas` · pastillas de estado según la tabla de dominio.
- **Notas anti-deriva:** nada de jerga de operación (sin "bandeja", sin "SLA"); el título de la tarjeta es fecha y hora, nunca el identificador técnico; el modo invitado ve vacío honesto, no historial de muestra.
- **Ficha UI de origen:** §E1 → "Mis solicitudes".

---

## Pantalla 2 — Detalle de solicitud (con acción)

- **Objetivo:** que el revisor decida sobre una solicitud con todo el contexto a la vista.
- **Rol(es):** `revisor` (el `solicitante` abre una variante de solo lectura, sin acciones de decisión).
- **App / shell:** Operación · desde la bandeja de pendientes.
- **Cómo se llega:** fila de la lista de pendientes → detalle. También desde la notificación de solicitud nueva.
- **Contenido y jerarquía:**
  1. Arriba: pastilla de estado + fecha y hora + código corto.
  2. Centro: asunto, descripción, datos del formulario, adjuntos si hay; debajo, historial de etapas con marca de tiempo.
  3. Abajo: barra fija con las acciones.
- **Componentes:** encabezado con pastilla, bloques de datos, lista de historial, barra de acciones, hoja inferior de confirmación.
- **Densidad:** media-alta.
- **Acción primaria (única):** `Aprobar` → confirma en hoja inferior y cierra la solicitud como `aprobada`.
- **Acciones secundarias:** `Rechazar` (destructiva: estilo de peligro + confirmación con motivo obligatorio) · `Pedir más información` (deja la solicitud en `en_revision`).
- **Estados:**

  | Estado | Qué se ve | Copy exacto |
  |---|---|---|
  | Carga | Esqueleto del encabezado y de los bloques | — |
  | Vacío | No aplica: siempre se abre con una solicitud | — |
  | Error | Mensaje + reintentar; las acciones quedan fuera de alcance hasta cargar | `No pudimos cargar la solicitud.` / botón `Reintentar` |
  | Sin permiso | La barra de acciones **no se muestra** al rol de solo lectura | — |

- **Copy exacto:** botones `Aprobar` / `Rechazar` / `Pedir más información` · confirmación `¿Rechazar esta solicitud?` con campo `Motivo del rechazo` · éxito `Solicitud aprobada.`
- **Notas anti-deriva:** un solo primario (`Aprobar`); el rechazo siempre confirma y exige motivo; el copy de estado es idéntico al de la app cliente y al de la notificación; sin acciones deshabilitadas "educativas": lo que el rol no puede hacer se oculta.
- **Ficha UI de origen:** §E1 → "Detalle de solicitud".

---

Recordatorio: al escribir tu MD real, cada bloque necesita `Cómo se llega`, un solo primario y los cuatro estados. Reglas completas en `PANTALLAS_PARA_STITCH.md`; uso de la herramienta en `COMO_USAR_EN_STITCH.md`.
