# Backlog Atómico — VetET (`CG.plan`)

Orden canónico según `docs/RECETA_MENOS_REWORK.md` y `EMPEZAR_AQUI.md`.

## Fase 0 — Puertas de Entrada (Cerradas)
- [x] `CG.clarify` — `docs/PROJECT_PROFILE.md`
- [x] `CG.specify` — `docs/specs/EXPEDIENTE_VETET.md`
- [x] `CG.challenge` — Constitution en `docs/PROJECT_PROFILE.md` §B
- [x] `T-UX` — Roles: Super Admin, Admin Clínica, Veterinario (licencia), Recepción, Auxiliar

## Fase 1 — Base, CI, Auth y Offline DB
- [ ] `T01` — Scaffold Flutter modular en `C:\src\apk_mejoradas\app\` (`pubspec.yaml`, flavors `dev/staging/prod`, `go_router`, `flutter_riverpod`)
- [ ] `T02` — CI en GitHub Actions (`.github/workflows/ci.yml`: `flutter analyze`, `flutter test`, cobertura)
- [ ] `T03` — Esquema Drift (SQLite) con migraciones versionadas + cola de sincronización offline (`sync_queue`)
- [ ] `T04` — Conexión Supabase (`dev`) + Seed + Smoke test
- [ ] `T05` — Módulo `auth` + `onboarding_clinic` (Crear clínica 7 días, Código invitación, Solicitar acceso) + tests núcleo

## Fase 2 — Puertas UI/Datos y Consulta 4 Pasos
- [ ] `T-DATOS` — Contrato de datos en `docs/CONTRATO_DATOS.md` (entidades, RLS, repositorios)
- [ ] `T-TEMA` — Tema visual Material 3 en `docs/TEMA_VISUAL.md` (con logo/colores corporativos)
- [ ] `T-UI` — Fichas de pantalla + matriz `puedeAbrir` en `docs/ACTOR_UX_UI.md`
- [ ] `T06` — Módulos `patients` + `consultation` (4 pasos offline-first: Diagnóstico, Diagrama anatómico, Cotización, Firma digital)

## Fase 3 — PDF, Ticket 58 mm, Sync, IA y Auto-Update
- [ ] `T-OFFLINE` — Pruebas de reconexión y cola `Pendiente de envío` en teléfono físico
- [ ] `T-PUSH` — Notificaciones push / avisos locales
- [ ] `T07` — Módulo `reports_printing` (PDF con folio, WhatsApp, ticket térmico 58 mm), `ai_assistant` (OpenAI) y Auto-Update APK (`MODULO_ACTUALIZACION.md`)

## Fase 4 — Agenda, Panel SaaS y Cierre
- [ ] `T08` — Módulos `agenda`, `saas_admin` (Panel Super Admin) y `updates_payments` (interfaz pasarela)
- [ ] `CG.converge` — Verificación final, `scripts/registro.ps1`, publicación de APK y manuales por rol
