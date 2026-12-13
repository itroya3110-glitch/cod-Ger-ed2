# Auditoría visual por pantalla

Registro de la comparación entre **lo implementado** y **la ficha UI** de cada pantalla.

> Puerta: en `docs/CHECKLIST.md` Fase 4 ninguna pantalla se cierra sin su fila aquí.  
> La puerta `DONE` completa es canónica en `docs/RECETA_MENOS_REWORK.md`.

## Método

1. Abrir la **ficha UI** de la pantalla en `docs/ACTOR_UX_UI.md` (§E1).
2. Abrir la fuente visual adoptada si existe: MD de `docs/stitch/` o el HTML adoptado.
3. Ejecutar la app en el **dispositivo del perfil**. Si el perfil es teléfono, se audita en el **teléfono físico**, no en emulador ni en Chrome.
4. Recorrer la pantalla con el **rol real** (login del rol, no atajo de desarrollo).
5. Marcar la checklist de abajo. Toda diferencia se anota, aunque se corrija en el momento.
6. Corregir → volver a mirar en el dispositivo → anotar evidencia en `docs/evidencias/REGISTRO.md`.

**Una pantalla a la vez.** Implementar → auditar → siguiente. No auditar tres pantallas juntas al final.

### Prioridad de la fuente

| Situación | Fuente que manda |
|---|---|
| Hay ficha UI y MD | Ficha UI (el MD es apoyo visual) |
| Hay HTML adoptado (V1 final) | Ficha UI para comportamiento; HTML para estilo |
| Solo UI estándar (V3) | Ficha UI + auditoría estándar de la checklist |
| No hay ficha UI | **No se audita: falta cerrar T-UI** (`docs/TASKS.md`) |

## Checklist por pantalla

- [ ] **Un solo** botón primario; secundarios diferenciados.
- [ ] Estado **vacío** honesto: sin historial falso ni datos de relleno.
- [ ] Estado de **carga** sin datos inventados (skeleton o spinner).
- [ ] Estado de **error** con mensaje claro en español y forma de reintentar.
- [ ] Acciones **destructivas** o irreversibles con confirmación.
- [ ] Copy de los estados de dominio **idéntico** al de la otra app (cliente y ops) y al de push/offline.
- [ ] **Entrada visible** en la navegación del rol (coincide con `Cómo se llega` de la ficha).
- [ ] Visibilidad por rol = matriz `puedeAbrir`: lo prohibido está **oculto**, no deshabilitado sin explicación.
- [ ] Accesibilidad básica: contraste legible, área de toque suficiente, foco/orden de teclado según plataforma.
- [ ] Sin jerga de operación en la app cliente.
- [ ] **Cero** placeholders, textos “próximamente” o pantallas de laboratorio.
- [ ] **Cero** `onPressed` vacío o acción que no hace nada.
- [ ] Sin demos, seeds visibles ni atajos de QA.

## Registro

| Fecha | Pantalla | Rol | Fuente (ficha UI / MD / HTML) | Diferencias encontradas | Corregido | Evidencia |
|---|---|---|---|---|---|---|
| _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | ficha UI | _(pendiente)_ | sí/no | REGISTRO fila _(pendiente)_ |
| | | | | | | |
| | | | | | | |

Reglas de la tabla:

- Una fila **por pantalla y por rol** auditado.
- `Corregido = no` exige una fila en `docs/TASKS.md` con responsable; no se cierra el módulo.
- `Evidencia` apunta a la fila de `docs/evidencias/REGISTRO.md` (captura o smoke observado).

## Diferencias recurrentes

Si la misma diferencia aparece en tres pantallas, no es un descuido: es un principio mal definido.

| Diferencia repetida | Origen probable | Qué corregir en el molde del proyecto |
|---|---|---|
| Dos primarios compitiendo | Principios §E0 sin cerrar | `docs/ACTOR_UX_UI.md` §E0 |
| Copy de estado distinto por app | Tabla de copy 1:1 incompleta | `docs/ACTOR_UX_UI.md` §E0 + `docs/OFFLINE.md` |
| Pantalla sin entrada visible | `Cómo se llega` vacío | `docs/manual/AUDITORIA_NAVEGACION.md` |
| Acción visible que el rol no puede | Matriz `puedeAbrir` no aplicada | `docs/ACTOR_UX_UI.md` §F |

Patrón nuevo y general → ficha en `docs/LECCIONES_APRENDIDAS.md`.

## Salidas de esta auditoría

- Filas PASS en `docs/evidencias/REGISTRO.md`.
- Capturas reales para el manual por rol.
- Entrada en `docs/manual/AUDITORIA_NAVEGACION.md` si apareció una pantalla huérfana.
