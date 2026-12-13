# Empezar aquí

## 1. Abre el proyecto en Cursor

Copia el contenido de **Código Germinación** dentro de la carpeta de tu app y ábrela en Cursor.

## 2. Nuevo chat

El asistente preguntará: **¿Sobre qué aplicativo vamos a trabajar hoy?**

## 3. Elegir la ruta (Clarify)

Tras nombrar la app, cierra **Clarify** en `PROJECT_PROFILE.md` (o escribe `CG.clarify`):

1. **Plataforma(s):** Android / iOS / Web / Windows / macOS / Linux…
2. **Datos:** siempre nube directa — **Firebase**, **Supabase** o **hosting web**. El agente recomienda una; tú decides.
3. **Ritmo:** demo rápido o proyecto completo — CI **siempre** en el remoto del perfil (**GitHub Actions o GitLab CI**, marcar uno) — `docs/CI_CD.md`. Demo: `docs/MODO_DEMO.md`.
4. Flujo crítico, roles, hecho del día 1, fuera de alcance

Luego: `CG.specify` (expediente/MD) → `CG.challenge` (reglas) → `CG.plan` (`TASKS.md`) → `CG.implement` → `CG.converge`.

**Producto/UI (cuatro puertas antes de maquetar)**

1. `T-UX` — `docs/ACTOR_UX_UI.md` §§B–D: roles, modos y flujo por rol. Se cierra **antes de Plan**.
2. `T-DATOS` — `docs/CONTRATO_DATOS.md`: entidades, campos, estados, permisos, repositorio y proveedor. Regla `21`.
3. `T-TEMA` — `docs/TEMA_VISUAL.md`: contexto de uso, marca, color, tipografía, forma, densidad, movimiento + galería aprobada en el dispositivo. Regla `23`.
4. `T-UI` — `docs/ACTOR_UX_UI.md` §§E–G: ficha por pantalla + matriz `puedeAbrir`. Regla `20`.

Ninguna pantalla se implementa sin tema cerrado, ficha UI y contrato de datos.

**Visual**

- **V1 Stitch (MD-first):** `PANTALLAS_PARA_STITCH.md` → implementar desde el MD. HTML a mano solo al final. **Sin MCP ni ID.**
- V2 diseño externo · V3 UI estándar · V4 sin UI.

**Datos:** `CAMINO_POR_STACK.md` — D1 Firebase nube · D2 Supabase nube · D3 hosting web. Entorno de **dev** separado de producción; sin emulador ni stack local.

**Android APK directo:** auto-update **obligatorio**; prueba en teléfono. No Chrome/AVD como estándar.

## 4. Orden operativo

```text
idea → CG.clarify → CG.specify (G/W/T) → CG.challenge (reglas §6)
→ T-UX Actor UX (roles y flujos) → CG.plan (TASKS)
→ T01 scaffold → T02 CI → T03/T04 seed+smoke → T05 auth+tests núcleo
→ T-DATOS contrato de datos → T-TEMA tema + galería → T-UI fichas de pantalla + puedeAbrir
→ T06 flujo en dispositivo del perfil
→ T-PUSH + T-OFFLINE si dual-app/APK (o N/A+motivo)
→ T07 auto-update si APK → CG.converge (+ publicar artefacto) → staging/prod
→ T-E2E Patrol + capturas (último paso) → quitar Patrol → release final → manuales por rol
```

Detalle: `docs/RECETA_MENOS_REWORK.md` · challenge: `docs/ANALISIS_REGLAS_NEGOCIO.md`.  
Datos = proyecto de **dev en la nube** (Firebase / Supabase / hosting web), nunca emulador ni prod; producto = teléfono/navegador/desktop según perfil.

## 5. Evidencia

- `VERIFICACION.md`, `evidencias/REGISTRO.md`, `CHECKLIST.md`, `TASKS.md`
- La fila de evidencia se escribe sola: `.\scripts\registro.ps1 -Tarea "T05" -Comando "flutter test"`
- Bitácora única: `docs/BITACORA_DESARROLLO.md` (tiempos para cobro + retrospectiva)
- **Sin fila PASS en REGISTRO no hay DONE.** Puertas **Push + Offline** (T-PUSH / T-OFFLINE) si dual-app/APK — ver regla `18` y `docs/OFFLINE.md` (N/A solo con motivo).
- APK directo: regla `19` — publicar al cerrar rebanada o al anunciar prueba. Lecciones: `docs/LECCIONES_APRENDIDAS.md`.

## 6. Si eliges Stitch (V1)

1. Generar `PANTALLAS_PARA_STITCH.md`.
2. Implementar desde el MD; probar con APK en el teléfono.
3. Pegar el MD en Stitch cuando quieras (paralelo).
4. Al terminar el visual: si prefieres Stitch, pasa el HTML a mano.

## 7. Datos

Abrir `CAMINO_POR_STACK.md` según Firebase o Supabase. Pre-flight antes de features.

## 8. Archivos clave

| Archivo | Uso |
|---------|-----|
| `docs/CHECKLIST.md` | fases y puertas |
| `docs/PROJECT_PROFILE.md` | Clarify, constitution, rutas |
| `docs/TASKS.md` | backlog atómico + Converge |
| `docs/RECETA_MENOS_REWORK.md` | **fuente única**: orden canónico, puerta DONE, tamaños |
| `docs/LECCIONES_APRENDIDAS.md` | errores reales: evitar / resolver (leer antes de codear) |
| `docs/ACTOR_UX_UI.md` | Actor UX + Actor UI: roles, flujos, fichas de pantalla, `puedeAbrir` |
| `docs/CONTRATO_DATOS.md` | contrato de datos antes de maquetar (T-DATOS) |
| `scripts/registro.ps1` | escribe la fila de evidencia del REGISTRO |
| `docs/DIAGNOSTICO_POR_LOGS.md` | ante un error: log primero, comandos por capa (regla `22`) |
| `docs/PRUEBAS_AUTOMATIZABLES.md` | qué comprueba un test y qué hay que mirar con los ojos |
| `docs/MODO_DEMO.md` | ritmo demo: Clarify + expediente 1–8 + T01–T07 |
| `docs/ANALISIS_REGLAS_NEGOCIO.md` | CG.challenge — excepciones de reglas |
| `docs/BITACORA_DESARROLLO.md` | tiempos y cobro |
| `docs/stitch/PANTALLAS_PARA_STITCH.md` | MD pegable + fuente UI |
| `docs/database/CAMINO_POR_STACK.md` | camino Firebase/Supabase |

