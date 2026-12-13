# Cómo usar el MD en Stitch — guía para la persona

> Ruta **V1** de `docs/CHECKLIST.md` (Fase 2V). Flujo **MD-first**: el MD es la fuente de la UI; el diseño visual es opcional y llega después.  
> Plantilla: `PANTALLAS_PARA_STITCH.md`. Ejemplo de formato: `PLANTILLA_EJEMPLO.md`.  
> **Puerta DONE:** canónica en `docs/RECETA_MENOS_REWORK.md`. No se copia aquí.

## Reglas del kit (no negociables)

- **No se usa MCP de Stitch.** El agente no se conecta a la herramienta.
- **No se piden IDs** de proyecto, de archivo ni de pantalla. Si te los pide, está mal.
- **El HTML no bloquea el inicio.** La implementación arranca con el MD.
- **Nada se maqueta sin ficha UI** en `docs/ACTOR_UX_UI.md` §E1 (tarea `T-UI`, regla `20`) ni sin contrato de datos (`T-DATOS`, regla `21`).
- El MD **no** inventa pantallas ni roles: sale del Actor UX/UI.

## Pasos

### 1. Generar el MD

Pide al agente que rellene `PANTALLAS_PARA_STITCH.md` a partir de las fichas UI ya cerradas. Un bloque por pantalla del flujo, en orden.

- [ ] Actor UX y Actor UI cerrados (`docs/ACTOR_UX_UI.md` §G).
- [ ] MD con cabecera de producto + tema + un bloque por pantalla.
- [ ] Sin nombres reales, datos sensibles ni secretos.

### 2. Pegarlo en la herramienta (en paralelo, opcional)

Tú, no el agente:

1. Abre la herramienta de diseño.
2. Pega el MD completo (o pantalla por pantalla si el prompt es largo).
3. Genera, itera y guarda lo que te guste.

Esto ocurre **mientras** el agente ya está implementando. No hay espera.

### 3. Implementar desde el MD (sin esperar el visual)

El agente trabaja así:

1. Tema base desde la **ficha de `docs/TEMA_VISUAL.md`** (`T-TEMA`, ya cerrada), no desde los tokens que improvise la herramienta. Si el diseño generado propone otro color o tipografía, manda la ficha; cambiarla es una decisión anotada, no un cambio silencioso.2. Una pantalla a la vez: implementar → revisar en el dispositivo del perfil → siguiente.
3. Cada pantalla 1:1 contra su bloque del MD **y** contra su ficha UI.
4. Registro en `docs/AUDITORIA_VISUAL.md` y evidencia en `docs/evidencias/REGISTRO.md`.

### 4. Solo al final del visual: pegar el HTML a mano (si adoptas el diseño)

Cuando el visual esté cerrado y decidas adoptarlo:

1. Exporta el HTML desde la herramienta.
2. **Pégalo tú a mano** en el repo (p. ej. `export/screens/`), junto con la captura de cada pantalla.
3. Avisa al agente qué pantallas adopta ese diseño.
4. El agente adapta **pantalla por pantalla**.

- [ ] HTML y capturas en el repo, por pantalla.
- [ ] Lista explícita de pantallas que adoptan el diseño.
- [ ] Fuente visual anotada en `docs/CHECKLIST.md` Fase 2V.

## Si adoptas el HTML: alinear pantalla por pantalla

Pintar los colores **no** es adoptar el diseño. El HTML manda **estructura**, no solo tokens.

| Qué alinear | Qué revisar |
|---|---|
| Layout | Cabecera, secciones, grilla o lista, orden de bloques |
| Jerarquía | Qué es título, qué es secundario, qué domina la pantalla |
| Radios y forma | Botones, tarjetas, campos, pastillas |
| Densidad y espaciado | Alto de fila, márgenes, tamaño de tap |
| Copy | Textos exactos del MD (el copy manda sobre el diseño) |
| Estados | Carga, vacío, error, sin permiso también con el estilo nuevo |
| Componentes | Los del diseño, no los por defecto del framework |

- [ ] Inventario 1:1 por pantalla: layout + jerarquía + radios + copy.
- [ ] Auditoría contra la **captura** de la pantalla, no contra “se ve parecido”.
- [ ] Un solo primario por pantalla tras el rediseño.
- [ ] Matriz `puedeAbrir` respetada: el rediseño no destapa lo que un rol no debe ver.

> Marcar “estilo adoptado” con solo el tema aplicado sobre pantallas viejas es un defecto conocido, no un atajo.

## Errores frecuentes

| Síntoma | Causa | Qué hacer |
|---|---|---|
| “Espero el diseño para empezar” | Se trató el visual como bloqueante | Implementar desde el MD ya |
| El agente pide un ID o intenta conectarse | Se salió del flujo MD-first | Rechazar; solo MD y HTML manual |
| Se ve el color nuevo pero la pantalla es la vieja | Solo se aplicaron tokens | Reconstruir la pantalla contra el HTML y su captura |
| El diseño trae una pantalla que nadie pidió | La herramienta improvisó | No implementarla; si hace falta, primero Actor UX |
| El copy del diseño contradice el MD | Texto generado por la herramienta | Manda el MD (y el copy de estados 1:1 entre apps) |
| Aparecen datos de ejemplo en la app | Se copió el contenido de muestra del diseño | Quitarlos; vacíos honestos |

## Si no usas Stitch

Otras rutas de `docs/CHECKLIST.md` Fase 2V: diseño externo, solo tokens, o UI estándar del framework. En todos los casos el MD y las fichas UI siguen siendo obligatorios; anota `N/A — motivo` para la parte de HTML.
