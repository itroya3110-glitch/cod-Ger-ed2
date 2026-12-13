# Modo demo rápido

Cuando `PROJECT_PROFILE.md` marca **ritmo = demo rápido**, el molde se **acota**, no se salta. La CI del remoto elegido sigue siendo obligatoria.

Ver también: `docs/PILOTO_UN_DIA.md` (piloto de un día; K-01 permanece abierto).

## Qué sí se exige

1. **Clarify C1–C6 + C10–C15** cerrado en `PROJECT_PROFILE.md`. C14–C15 (marca y contexto de uso) se responden en dos líneas y alimentan `T-TEMA`. C13 es el que marca el ritmo: en demo se declara `demo` y el control 2b (cobertura de dominio) queda informativo; el resto del kit asume **proyecto completo**. C10–C12 (dispositivo de prueba, remoto/CI, canal de distribución Android) **no** se saltan en demo: sin ellos no se sabe dónde se prueba, dónde corre la CI ni cómo llega el artefacto. C7–C9 pueden ir `N/A` + motivo.
2. **Expediente** `docs/EXPEDIENTE_TECNICO.md`: secciones **1–8** rellenas (pueden ser breves).
3. **TASKS** solo **T01–T07** (+ **T-UX**, **T-DATOS**, **T-TEMA**, **T-UI**, + **T-PUSH** / **T-OFFLINE** si dual-app o APK).
3b. **Puertas de producto acotadas al flujo crítico:** `T-UX` solo con los roles de ese flujo; `T-DATOS` solo con sus entidades (`docs/CONTRATO_DATOS.md`); `T-TEMA` en versión corta (§A + §B + ficha de tema + galería; el resto `N/A`); `T-UI` solo con las pantallas de ese flujo + matriz `puedeAbrir`. La matriz **no** se salta: es lo que evita pantallas huérfanas y acciones prohibidas visibles. Acotar sí, omitir no. No abrir T08+ de feature en demo.
4. **Bitácora** `docs/BITACORA_DESARROLLO.md` en cada sesión (tiempos reales; no inventar minutos).
5. CI verde en el **remoto del perfil** (GitHub Actions **o** GitLab CI).
6. Smoke en el **dispositivo del perfil**. Puerta DONE fail-closed: sin fila PASS en `docs/evidencias/REGISTRO.md` no hay `DONE`.
7. Si el perfil tiene **par cliente+ops** o **Android APK**: **T-PUSH** + **T-OFFLINE** con PASS en REGISTRO. **No** se saltan en demo; solo `N/A` + motivo (p. ej. web-only / sin par). Ver `docs/OFFLINE.md`, `docs/specs/MODULO_NOTIFICACIONES_PUSH.md`, regla `18`. Push: Function + IAM (**4.37**). Offline: un kick cabecera+líneas; pull vacío no borra.
8. Si hay **APK directo**: publicar al cerrar la rebanada o al anunciar prueba, agrupando el turno en un publish (regla `19`). El APK solo en `build/` no cierra T07.

## Qué no se exige

- No rellenar **todas** las secciones 1–16 del expediente. Las **9–16** pueden ir como **`N/A` + una línea de motivo** (p. ej. “demo: sin producción”).
- Specs sueltos en `docs/specs/` opcionales (el expediente hace de backlog).
- Manual por rol y runbook de producción: `N/A` si se acuerda.
- Anexos 17–20: no aplican al ritmo demo.

## Cómo marcarlo

En `PROJECT_PROFILE.md` → Ritmo de entrega → **Demo rápido**.  
En el expediente: **Ritmo:** demo rápido.

## Orden mínimo

```text
CG.clarify (C1–C6 + C10–C15)
→ CG.specify (expediente 1–8)
→ CG.challenge (flujo crítico, máx. ~6 reglas)
→ T-UX acotado (roles y flujo del caso crítico)
→ CG.plan (TASKS T01–T07)
→ T01…T05 → T-DATOS (contrato) → T-TEMA (tema + galería) → T-UI (fichas + puedeAbrir) → T06 en dispositivo del perfil
→ T-PUSH + T-OFFLINE si cliente+ops / APK (o N/A+motivo)
→ T07 auto-update si APK directo
→ bitácora + REGISTRO
```

Punto de entrada: `EMPEZAR_AQUI.md`. Detalle de tareas: `docs/TASKS.md`.

