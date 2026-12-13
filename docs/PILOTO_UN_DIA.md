# Piloto de un día — validación del molde

Guion para correr Código Germinación de punta a punta en una jornada y **medir el molde**.

> **No es una promesa de plazo al cliente.** Es una prueba de que el kit funciona y dónde roza.  
> Cierra el ítem **K-01** de `docs/DEUDA_CODIGO_GERMINACION.md` cuando se complete con tiempos reales.  
> Ritmo: demo (`docs/MODO_DEMO.md`). Orden y puerta `DONE`: `docs/RECETA_MENOS_REWORK.md`.

## Antes de empezar

- [ ] Proyecto de juguete elegido (dominio simple, un flujo crítico, 2 roles como máximo).
- [ ] Remoto creado (GitHub **o** GitLab) y elegido en `docs/PROJECT_PROFILE.md`.
- [ ] Teléfono físico a mano si el perfil es Android APK.
- [ ] `docs/BITACORA_DESARROLLO.md` abierta; se anota hora de inicio de cada bloque.

## Bloques

| Bloque | Duración prevista | Objetivo | Entregable |
|---|---:|---|---|
| B1 · Descubrimiento + Clarify | 45 min | Plataforma, nube/local, flujo crítico, roles, fuera de alcance | Tabla Clarify cerrada en `docs/PROJECT_PROFILE.md` + G/W/T (3–8) y challenge en `docs/EXPEDIENTE_TECNICO.md` |
| B2 · Actor UX | 30 min | Roles reales (modos marcados **no rol**) y flujo por rol | §§B–D de `docs/ACTOR_UX_UI.md` |
| B3 · Plan + TASKS | 30 min | Stack, backlog atómico, comandos de verificación | `docs/TASKS.md` T01–T07 + `docs/VERIFICACION.md` |
| B4 · T01–T02 scaffold + CI | 60 min | App corre y pipeline verde en el remoto del perfil | Build del perfil OK + pipeline PASS (`docs/CI_CD.md`) |
| B5 · T-DATOS contrato de datos | 30 min | Entidades, campos, estados y dueño del dato **antes** de maquetar | `docs/CONTRATO_DATOS.md` relleno |
| B6 · T-UI fichas de pantalla | 45 min | Ficha UI por pantalla del flujo + matriz `puedeAbrir` | §§E–G de `docs/ACTOR_UX_UI.md` |
| B7 · T03–T04 datos | 45 min | Seed + reglas/RLS con casos +/− y 1 escritura desde dispositivo | PASS en `docs/evidencias/REGISTRO.md` |
| B8 · T05–T06 flujo crítico | 120 min | Auth + flujo punta a punta en el dispositivo del perfil | Pantallas 1:1 con su ficha UI + PASS en REGISTRO |
| B9 · T-PUSH + T-OFFLINE | 60 min | Push bidireccional y humo offline reales, o `N/A` + motivo | PASS en REGISTRO (`docs/OFFLINE.md`, `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`) |
| B10 · Publicación del APK | 30 min | APK en el teléfono del dueño, no en `build/` | Bump + arm64 + subida + HEAD 200 (`docs/PUBLISH_APK.md`, `scripts/upload_apk.ps1`) |
| B11 · Cierre | 30 min | Medir el molde, no presumir | Bitácora con totales + `docs/CHECKLIST.md` sincronizado + roces en `docs/DEUDA_CODIGO_GERMINACION.md` |

Si el perfil no es Android APK: B10 es `N/A` + motivo, y el entregable es el smoke en el dispositivo del perfil (navegador / desktop).

## Reglas del piloto

1. No saltar puertas “porque es un piloto”. Si se salta una, se anota como puerta saltada.
2. Un bloque que se pasa de tiempo **no** se estira: se corta y se anota el motivo.
3. Cada bloque termina con su entregable escrito, aunque sea breve.
4. Sin nombres de clientes reales ni datos personales en el piloto.

## Qué se mide

| Métrica | Cómo se toma | Para qué |
|---|---|---|
| Minutos reales por bloque | Hora de inicio/fin en la bitácora | Base de cobro y de estimación honesta |
| Número de reworks | Cada vez que se rehace algo ya “terminado” | Detectar qué puerta llegó tarde |
| Número de puertas saltadas | Contar `N/A` sin motivo + checks marcados sin evidencia | Medir si el molde es realista |
| Bloqueos externos | Minutos perdidos en auth, runners, permisos de nube | Alimenta **K-02** |

## Resultado (rellenar en el piloto)

| Bloque | Previsto | Real | Reworks | Puertas saltadas | Nota |
|---|---:|---:|---:|---:|---|
| B1 Clarify | 45 | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |
| B2 Actor UX | 30 | _(pendiente)_ | | | |
| B3 Plan + TASKS | 30 | _(pendiente)_ | | | |
| B4 Scaffold + CI | 60 | _(pendiente)_ | | | |
| B5 Contrato de datos | 30 | _(pendiente)_ | | | |
| B6 Fichas UI | 45 | _(pendiente)_ | | | |
| B7 Datos | 45 | _(pendiente)_ | | | |
| B8 Flujo crítico | 120 | _(pendiente)_ | | | |
| B9 Push + offline | 60 | _(pendiente)_ | | | |
| B10 Publicar APK | 30 | _(pendiente)_ | | | |
| B11 Cierre | 30 | _(pendiente)_ | | | |
| **Total** | **525** | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ | |

## Cierre del piloto

- [ ] Tiempos reales en `docs/BITACORA_DESARROLLO.md` con total.
- [ ] Filas PASS (o `N/A` + motivo) en `docs/evidencias/REGISTRO.md`.
- [ ] Roces del molde anotados en `docs/DEUDA_CODIGO_GERMINACION.md` (**K-01**, **K-02**).
- [ ] Patrones nuevos de app en `docs/LECCIONES_APRENDIDAS.md`.
- [ ] Una conclusión: ¿qué bloque hay que rediseñar en el kit?
