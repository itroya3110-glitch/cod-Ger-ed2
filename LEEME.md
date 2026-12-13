# Código Germinación

**Versión 2.17** (ver `KIT_VERSION.md`).

Kit reutilizable de documentación y reglas para que un agente de IA desarrolle **apps a medida** de forma ordenada. No es una app: es el molde que se copia dentro del proyecto.

## Para quién

- Quien desarrolla apps a medida con ayuda de un agente y necesita un proceso repetible.
- Proyectos pequeños con dueño real: demo rápida o proyecto completo.
- No sustituye al criterio técnico; obliga a dejar evidencia.

## Cómo se empieza

1. Copiar el contenido del kit dentro de la carpeta del proyecto.
2. Leer `EMPEZAR_AQUI.md` (ruta de arranque y Clarify).
3. El agente lee `AGENTS.md` y pregunta sobre qué aplicativo se trabaja.
4. Secuencia: `CG.clarify` → `CG.specify` → `CG.challenge` → `CG.plan` → `CG.implement` → `CG.converge`.

## Mapa de carpetas

| Ruta | Qué contiene |
|---|---|
| `AGENTS.md` | Instrucciones del agente: fases, reglas clave, orden de lectura |
| `EMPEZAR_AQUI.md` | Punto de entrada humano |
| `KIT_VERSION.md` | Versión del kit e historial |
| `docs/` | Proceso: `WORKFLOW`, `CHECKLIST`, `TASKS`, `RECETA_MENOS_REWORK`, `PROJECT_PROFILE` |
| `docs/ACTOR_UX_UI.md` | Producto antes de la UI: roles, flujos, fichas de pantalla, matriz `puedeAbrir` |
| `docs/CONTRATO_DATOS.md` | Entidades, campos, estados y dueño del dato |
| `docs/specs/` | Spec por módulo (`PLANTILLA_MODULO.md`, push) |
| `docs/database/` | Stack de datos y caminos Firebase/Supabase |
| `docs/stitch/` | MD de pantallas para diseño visual |
| `docs/manual/` | Auditoría de navegación y manual por rol |
| `docs/evidencias/REGISTRO.md` | Evidencia PASS: sin fila no hay `DONE` |
| `scripts/` | Utilidades (p. ej. publicar el APK) |
| `.cursor/rules/` | Reglas operativas del agente |

## Las 5 reglas que nunca se saltan

1. **Evidencia antes de `DONE`.** Sin fila PASS en `docs/evidencias/REGISTRO.md` no hay tarea cerrada (`docs/RECETA_MENOS_REWORK.md`).
2. **Ninguna pantalla sin ficha UI.** Se cierra `docs/ACTOR_UX_UI.md` antes de maquetar.
3. **Contrato de datos antes de maquetar.** `docs/CONTRATO_DATOS.md` decide campos y estados; la UI no los inventa.
4. **Push y offline con prueba real** si hay móvil: `T-PUSH` y `T-OFFLINE` en dispositivos físicos, o `N/A` + motivo.
5. **El artefacto llega al dispositivo del dueño.** Un APK en `build/` no es una entrega (`docs/PUBLISH_APK.md`).

## Más

- Ritmo demo: `docs/MODO_DEMO.md` · Validar el molde: `docs/PILOTO_UN_DIA.md`
- Seguridad: `docs/SEGURIDAD.md` · Verificación: `docs/VERIFICACION.md` · CI: `docs/CI_CD.md`
- Memoria: `docs/LECCIONES_APRENDIDAS.md` · Deuda del molde: `docs/DEUDA_CODIGO_GERMINACION.md`

Secretos siempre fuera del repo: `.env` local (ver `.env.example`) y variables del remoto CI.
