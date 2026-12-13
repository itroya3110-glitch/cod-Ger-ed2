# Perfil del proyecto — Código Germinación

Fuente de verdad de Clarify, constitution, rutas y decisiones. Se cierra con `CG.clarify` y se completa en `CG.plan`.  
Puerta DONE: `docs/RECETA_MENOS_REWORK.md` §Puerta DONE. Fases: `docs/WORKFLOW.md`.

**Proyecto:** VetET · **Fecha:** 2026-12-13 · **Responsable de negocio:** Dueño del producto

## A) Clarify (`CG.clarify`)

Sin esta tabla cerrada no hay Plan. En **ritmo demo** el mínimo es **C1–C6 + C10–C15** (`docs/MODO_DEMO.md`): dispositivo, remoto/CI y canal de distribución nunca se dejan en blanco. Solo C7–C9 admiten `N/A` + motivo.

| # | Pregunta | Respuesta | Estado |
|---|---|---|---|
| C1 | Flujo crítico de valor (1 frase) | Gestión veterinaria multi-clínica offline-first: consulta en 4 pasos (diagnóstico, diagrama, cotización, firma), informe PDF/ticket 58 mm e IA anatómica. | ☑ |
| C2 | Usuario principal y roles (modos ≠ roles) | Super Admin (Panel SaaS), Administrador de clínica, Veterinario (con licencia), Recepción y Auxiliar. | ☑ |
| C3 | Plataforma(s): Android / iOS / Web / Windows / macOS / Linux | Android (principal) + Web (preparada). | ☑ |
| C4 | Datos: **D1 Firebase nube** / **D2 Supabase nube** / **D3 hosting web**. Siempre conexión directa: sin emulador ni stack local. El agente recomienda una, el dueño decide | **D2 Supabase nube** (Postgres + RLS + Storage), entorno `dev` separado de `prod`. | ☑ |
| C5 | Ritmo: demo rápido / proyecto completo | Proyecto completo (evolutivo por fases). | ☑ |
| C6 | “Hecho del día 1” (qué se ve funcionando) | App Flutter instalada en Android con Auth, Onboarding multi-clínica y base offline-first (Drift) operativa. | ☑ |
| C7 | Fuera de alcance (lista corta y explícita) | Pasarela de pagos real conectada (solo interfaz lista) y publicación en Play Store en v1 (se distribuye por APK directo). | ☑ |
| C8 | Offline: ¿qué debe funcionar sin red? (`docs/OFFLINE.md`) | Consulta completa en 4 pasos, borradores locales, fotos/diagramas y cola `Pendiente de envío` con sync automática al volver la red. | ☑ |
| C9 | Pagos: ¿hay cobro? ¿dónde ocurre? | Suscripción SaaS de clínicas (transferencia en modo prueba + interfaz lista para pasarela de tarjeta). | ☑ |
| C10 | Dispositivo de prueba (teléfono físico / navegador / desktop) | Teléfono Android físico. | ☑ |
| C11 | Remoto y CI: **GitHub Actions** o **GitLab CI** (marcar uno) | **GitHub Actions** | ☑ |
| C12 | Distribución Android: Play / **APK directo** / `N/A` + motivo | **APK directo** (auto-update obligatorio). | ☑ |
| C13 | Ritmo: **proyecto completo** / demo-piloto. Si completo: carpetas de dominio y umbral de cobertura | `completo · lib/features/*/domain,lib/core/database · 80%` | ☑ |
| C14 | **Marca**: ¿hay logo, colores corporativos o manual de marca? ¿Dónde están los archivos? Si no hay, el agente propondrá el tema en `T-TEMA` | Tiene logo/colores corporativos (los entregará en `T-TEMA`). | ☑ |
| C15 | **Contexto real de uso**: ¿exterior con sol, guantes, prisa, jornada larga, una mano? | Clínica y campo: exterior con sol, prisa, jornada larga y uso a una mano. | ☑ |

**Derivadas automáticas:**

- C12 = APK directo → auto-update obligatorio (`docs/specs/MODULO_ACTUALIZACION.md`) + publicar al cerrar rebanada o al anunciar prueba (regla `19`, `docs/PUBLISH_APK.md`).
- C2 con par cliente+ops, o C12 = APK directo → **T-PUSH** + **T-OFFLINE** obligatorias (regla `18`).
- C4 → `docs/database/CAMINO_POR_STACK.md`: siempre nube directa (D1/D2/D3) con entorno de dev separado de producción. Otro destino (BD del cliente, on-premise) = excepción declarada por el dueño, con motivo aquí.
- C14/C15 → entran directos en `T-TEMA` (`docs/TEMA_VISUAL.md` §A y §B). Sin marca no se bloquea nada: el agente propone y lo anota como decisión.
- C13 = proyecto completo → **control 2b** de la puerta DONE activo: `scripts/cobertura.ps1` con esas rutas y ese umbral, y el job de cobertura habilitado en la CI (`docs/PRUEBAS_AUTOMATIZABLES.md`).

## B) Constitution (6–10 reglas no negociables)

Reglas del **proyecto**, no del kit. Si una regla se rompe, se para y se decide; no se “arregla después”.

| # | Regla no negociable | Por qué | Quién la puede cambiar |
|---:|---|---|---|
| 1 | **Aislamiento multi-clínica estricto (RLS):** ningún usuario de una clínica puede ver, editar o listar datos de otra clínica. | Privacidad clínica y seguridad SaaS. | Dueño del producto |
| 2 | **Offline-first real:** la app nunca dice "enviado" si la consulta está solo en cola local; todo borrador se guarda localmente ante pérdida de red. | Uso en campo sin señal; evita pérdida de información clínica. | Dueño del producto |
| 3 | **Inmutabilidad post-firma:** una consulta firmada no se edita; las correcciones se registran únicamente mediante nota aclaratoria con nuevo timestamp. | Validez legal y trazabilidad del informe (`INF-AAAAMMDD-XXXX`). | Dueño del producto |
| 4 | **Autorización por rol y licencia:** solo un Veterinario con licencia profesional puede firmar informes clínicos; Recepción/Auxiliar no firman diagnósticos. | Cumplimiento profesional y control de permisos. | Dueño del producto |
| 5 | **Separación dev/prod:** nunca se conecta la app de desarrollo ni pruebas a la base de datos de producción. | Evitar corrupción de datos reales de clínicas. | Dueño del producto |
| 6 | **Puertas previas a UI:** ninguna pantalla se implementa sin contrato de datos (`T-DATOS`), tema visual (`T-TEMA`) y ficha UI (`T-UI`). | Evitar retrabajo y mantener consistencia visual. | Arquitecto / Dueño |

## C) Rutas de decisión

### Visual (V1–V4) — marcar una

| Ruta | Qué es | Cuándo elegirla |
|---|---|---|
| ☑ V1 | Stitch **MD-first** (`docs/stitch/PANTALLAS_PARA_STITCH.md`) | Hay UI y no hay diseño previo; se implementa desde el MD (HTML a mano solo al final). |
| ☐ V2 | Diseño externo entregado (Figma u otro) | Ya existe diseño aprobado que hay que respetar 1:1. |
| ☐ V3 | Tokens / UI estándar del framework | UI interna o de operación; prioriza velocidad sobre marca. |
| ☐ V4 | Sin UI (API, servicio, batch) | No hay pantallas; `N/A` + motivo en Fase 2V. |

En V1–V3, antes de maquetar: Actor UX (`T-UX`) → contrato de datos (`T-DATOS`, `docs/CONTRATO_DATOS.md`) → tema visual (`T-TEMA`, `docs/TEMA_VISUAL.md`) → Actor UI (`T-UI`).
### Datos (D1–D3) — marcar una · siempre nube directa

| Ruta | Qué es | Cuándo elegirla |
|---|---|---|
| ☐ D1 | **Firebase en la nube** (Firestore + Auth + Storage + FCM) | Móvil primero, tiempo real, push nativo, poco backend propio. |
| ☑ D2 | **Supabase en la nube** (Postgres + RLS + Storage) | SQL relacional, reportes, RLS y migraciones versionadas. |
| ☐ D3 | **Hosting web / servidor propio** (MySQL/Postgres + API) | Ya hay servidor/ERP, o el dato no puede salir del proveedor actual. |

**Sin emulador ni stack local**: se trabaja contra un entorno de **dev en la nube** separado de producción. Offline-first no es una ruta, es una capacidad (`T-OFFLINE`).

| Campo | Valor |
|---|---|
| Recomendación del agente + motivo (una frase) | **D2 Supabase nube**: modelo relacional ideal para clínicas, pacientes, consultas, folios y aislamiento por RLS. |
| Decisión del dueño | **D2 Supabase nube** |
| Identificador del entorno **dev** | `vetet-dev` (pendiente URL/anonKey en `.env`) |
| Identificador del entorno **producción** | `vetet-prod` (pendiente URL/anonKey en `.env`) |

Detalle y pre-flight: `docs/database/STACK_DB.md`, `docs/database/CONECTAR_BD.md`, `docs/database/CAMINO_POR_STACK.md`.

## D) Supuestos y riesgos

| # | Supuesto | ¿Reversible? | Cómo se valida |
|---:|---|---|---|
| S1 | El módulo de IA (`VetAnatomia-OpenAI`) usará API key configurada por entorno/backend y degradará con gracia sin red. | ☑ Sí ☐ No | Prueba offline en teléfono físico. |
| S2 | Las impresoras térmicas de 58 mm se conectarán vía Bluetooth/sistema desde Android. | ☑ Sí ☐ No | Prueba de impresión de ticket 58 mm en dispositivo real. |
| S3 | El dueño entregará logo y colores corporativos antes de cerrar `T-TEMA`. | ☑ Sí ☐ No | Entrega de assets en `T-TEMA`. |

| # | Riesgo | Impacto | Mitigación | Responsable |
|---:|---|---|---|---|
| R1 | Conflictos de sincronización offline al editar un paciente desde dos dispositivos. | ☑ Alto ☐ Medio ☐ Bajo | Estrategia `last-write-wins` con timestamp servidor + cola de operaciones idempotente. | Arquitecto |
| R2 | Crecimiento del esquema local Drift al agregar nuevos módulos/especialidades. | ☐ Alto ☑ Medio ☐ Bajo | Migraciones versionadas obligatorias en Drift y pruebas de migración desde v1. | Arquitecto |

Riesgos de seguridad: `docs/SEGURIDAD.md`. Deuda del molde: `docs/DEUDA_CODIGO_GERMINACION.md`.

## E) Decisiones cerradas

Una fila por decisión cerrada. Las costosas o difíciles de revertir necesitan ADR.

| Fecha | Decisión | Alternativa descartada | Motivo | ¿ADR? |
|---|---|---|---|---|
| _(aaaa-mm-dd)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | ☐ |
| _(aaaa-mm-dd)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | ☐ |

## F) Estado del perfil

- [ ] Clarify cerrado (C1–C15; en demo, mínimo C1–C6 + C10–C15 y C7–C9 con `N/A` + motivo).
- [ ] Constitution con 6–10 reglas.
- [ ] Ruta visual V1–V4 y ruta de datos D1–D3 marcadas (con recomendación del agente y decisión del dueño anotadas).
- [ ] Supuestos y riesgos numerados.
- [ ] Decisiones cerradas con fecha.
- [ ] `docs/TASKS.md` refleja dispositivo de prueba y remoto CI de este perfil.
