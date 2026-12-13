# Expediente técnico — Código Germinación

Documento único del proyecto. Se abre en `CG.specify` y se cierra en Fase 7 (`docs/WORKFLOW.md`).  
Puerta DONE: `docs/RECETA_MENOS_REWORK.md` §Puerta DONE.

**Proyecto:** _(pendiente)_ · **Ritmo:** ☐ demo rápido ☐ proyecto completo · **Fecha:** _(pendiente)_

## Alcance según ritmo

| Ritmo | Qué se rellena | Specs sueltos |
|---|---|---|
| Demo rápido | **§§1–8** (breves). **§§9–16 = `N/A` + motivo** en una línea (ver `docs/MODO_DEMO.md`). §§17–20 no aplican. | No exigidos: los G/W/T viven aquí. |
| Proyecto completo | **§§1–20** completas. | `docs/specs/` por módulo, obligatorios. |

`N/A` sin motivo escrito no vale en ninguna sección.

## 1. Problema y resultado de negocio

Qué duele hoy y qué cambia cuando esto funcione. Métrica o señal observable de éxito.  
_(pendiente)_

## 2. Usuarios y roles

Roles reales y modos de sesión (modos ≠ roles). Quién usa cada app del perfil.  
Inventario detallado: `docs/ACTOR_UX_UI.md` §B. _(pendiente)_

## 3. Alcance incluido / excluido

Lista corta de lo que entra y lo que explícitamente **no** entra en esta entrega.  
_(pendiente)_

## 4. Flujo crítico

El camino de valor punta a punta, en pasos numerados. Es lo que se prueba en el dispositivo del perfil.  
_(pendiente)_

## 5. Given / When / Then

Mínimo **3** escenarios (3–8), con al menos un caso **“no puede”** (permiso, estado o validación).  
Cada paso del flujo UX debe tener aquí su G/W/T o un `smoke`. _(pendiente)_

## 6. Reglas de negocio

Reglas que el software debe hacer cumplir: quién, cuándo, con qué estado, con qué límite.  
_(pendiente)_

### 6.1 Excepciones del challenge

Salida de `CG.challenge`. Se copia aquí la tabla de `docs/ANALISIS_REGLAS_NEGOCIO.md`.  
`N/A` solo si no hay restricciones por rol ni por estado, con motivo. _(pendiente)_

## 7. Modelo de datos y contrato

Entidades, relaciones, estados y campos obligatorios. Contrato de datos: `docs/CONTRATO_DATOS.md`.  
_(pendiente)_

## 8. Arquitectura y stack

Ruta de datos D1–D3 y ruta visual V1–V4 del perfil, capas y estructura de carpetas.  
Decisión y motivo en `docs/PROJECT_PROFILE.md` §E. _(pendiente)_

## 9. Seguridad y permisos

Autenticación, autorización, rules/RLS, datos personales o sensibles, manejo de secretos.  
Ver `docs/SEGURIDAD.md`. _(pendiente / `N/A` + motivo en demo)_

## 10. Navegación por rol y matriz `puedeAbrir`

Shell, destinos visibles por rol y matriz de visibilidad; lo no permitido se oculta.  
Fuente: `docs/ACTOR_UX_UI.md` §§E2–F. Auditoría: `docs/manual/AUDITORIA_NAVEGACION.md`. _(pendiente)_

## 11. Integraciones

Servicios externos, credenciales por entorno, límites de cuota y qué pasa si el servicio cae.  
_(pendiente / `N/A` + motivo)_

## 12. Offline y sincronización

Qué funciona sin red, qué **no** se finge, cola, sync y anti-wipe.  
Guía: `docs/OFFLINE.md`. Evidencia: **T-OFFLINE** en REGISTRO. _(pendiente / `N/A` + motivo)_

## 13. Notificaciones push

Canales, payloads, background, permisos y matriz de envío.  
Spec: `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`. Evidencia: **T-PUSH** en REGISTRO. _(pendiente / `N/A` + motivo)_

## 14. Distribución y auto-update

Canal de entrega del perfil (Play / APK directo / web / desktop) y versionado.  
Si APK directo: `docs/specs/MODULO_ACTUALIZACION.md` + `docs/PUBLISH_APK.md`. _(pendiente / `N/A` + motivo)_

## 15. CI/CD

Remoto elegido (GitHub Actions **o** GitLab CI), jobs y ramas protegidas. CD opcional.  
Ver `docs/CI_CD.md`; comandos exactos en `docs/VERIFICACION.md`. _(pendiente / `N/A` + motivo)_

## 16. Observabilidad y errores

Logs, crash reporting, métricas, alertas y cómo se detecta un fallo en producción.  
_(pendiente / `N/A` + motivo)_

## 17. Pruebas y verificación

Tests del núcleo, smoke por fase y comandos reproducibles.  
Ver `docs/VERIFICACION.md` y `docs/evidencias/REGISTRO.md`. _(pendiente)_

## 18. Operación y runbook

Arranque, backup, restauración, rollback, incidentes y responsable de guardia.  
_(pendiente / `N/A` + motivo)_

## 19. Riesgos y deuda

Riesgos aceptados y deuda técnica con responsable y fecha.  
Deuda del molde: `docs/DEUDA_CODIGO_GERMINACION.md`. _(pendiente)_

## 20. Cierre y entregables

Qué se entrega, dónde está cada artefacto, manual por rol (`docs/manual/MANUAL_POR_ROL.md`, con las capturas de `T-E2E`) y totales de horas.  
Ver `docs/BITACORA_DESARROLLO.md` y `docs/LECCIONES_APRENDIDAS.md`. _(pendiente)_

## Estado del expediente

- [ ] §§1–8 rellenas.
- [ ] §§9–16 rellenas **o** `N/A` + motivo (demo).
- [ ] §§17–20 rellenas (proyecto completo).
- [ ] §6.1 con salida del challenge (o `N/A` + motivo).
- [ ] Refleja lo construido al cerrar (Fase 7 de `docs/CHECKLIST.md`).
