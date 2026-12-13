# Seguridad — revisión mínima (Código Germinación)

Revisión realista para apps a medida. No es una auditoría formal.

> Se revisa en **Fase 2 (Plan)** y otra vez antes de **staging** (`docs/CHECKLIST.md`).  
> La puerta `DONE` es canónica en `docs/RECETA_MENOS_REWORK.md`: aquí no se duplica.  
> `N/A` siempre con **motivo** escrito.

## 1. Secretos

- **Nunca** en el repo, ni en el chat, ni en capturas, ni en la bitácora.
- Solo en `.env` local (ignorado) y en variables del remoto CI (GitHub Actions o GitLab CI — `docs/CI_CD.md`).
- Plantilla sin valores: `.env.example` (marcadores tipo `CAMBIAR_ESTO`).
- Keystore y `key.properties` fuera del repo; ruta por variable.

**Si se filtró una clave:**

| # | Acción | Nota |
|---:|---|---|
| 1 | Rotar/revocar la clave en la consola del proveedor | Primero esto, antes de limpiar el repo |
| 2 | Quitarla del código y pasarla a `.env` / variable CI | No dejar el valor en un comentario |
| 3 | Limpiar historial si ya se hizo push | Reescritura de historial o repo nuevo |
| 4 | Revisar accesos/logs por uso indebido | Ventana desde la fecha de filtración |
| 5 | Registrar el incidente en la tabla de riesgos y en `docs/BITACORA_DESARROLLO.md` | Sin pegar el valor |

## 2. Autenticación y sesión

- [ ] Método de login definido en `docs/PROJECT_PROFILE.md`.
- [ ] Modo invitado (si existe) marcado como **modo, no rol** (`docs/ACTOR_UX_UI.md`).
- [ ] Cierre de sesión limpia estado local y caché offline sensible.
- [ ] Tokens no se escriben en logs.
- [ ] Recuperación de cuenta probada.
- [ ] Rol/claims resueltos en servidor, no solo en la UI.

## 3. Autorización (reglas / RLS)

- La **fuente** es la matriz `puedeAbrir` de `docs/ACTOR_UX_UI.md`.
- Ocultar en UI **no** es autorización: la regla debe negar el dato.
- Probar con casos **positivos y negativos** en el entorno de **dev** antes de tocar producción.

| Caso | Rol | Recurso | Esperado | Resultado |
|---|---|---|---|---|
| Positivo | _(pendiente)_ | _(pendiente)_ | permite | _(pendiente)_ |
| Negativo | _(pendiente)_ | dato de otro dueño | **deniega** | _(pendiente)_ |
| Negativo | modo invitado | escritura | **deniega** | _(pendiente)_ |

- [ ] Clave `service_role` / admin / service account **nunca** en el cliente ni en el APK.
- [ ] Operaciones privilegiadas solo en backend (Function / Edge Function).
- [ ] Colecciones/tablas nuevas cubiertas por regla (deny por defecto).

## 4. Datos personales y retención

| Dato | ¿Personal? | ¿Necesario? | Retención | Borrado |
|---|---|---|---|---|
| _(pendiente)_ | sí/no | sí/no | _(pendiente)_ | _(pendiente)_ |

- [ ] Se recoge el mínimo necesario.
- [ ] Sin datos reales de personas en seeds ni en capturas del manual.
- [ ] Ruta de borrado/exportación definida (o `N/A` + motivo).

## 5. Archivos y almacenamiento

- [ ] Reglas de Storage por dueño/rol probadas (+/−).
- [ ] Nombres de objeto no adivinables si el contenido es privado.
- [ ] Límite de tamaño y tipo validado en servidor.
- [ ] URLs firmadas con caducidad si el archivo es privado.

## 6. Transporte

- [ ] Solo HTTPS; sin certificados ignorados “para probar”.
- [ ] Sin endpoints de depuración abiertos en staging/producción.
- [ ] `apk_url` y descargas de auto-update por HTTPS + verificación SHA-256 (`docs/PUBLISH_APK.md`).

## 7. Dependencias

- [ ] Dependencias fijadas y actualizadas antes de staging.
- [ ] Sin paquetes abandonados en el flujo crítico.
- [ ] Analyze/lint del stack en verde en CI (`docs/VERIFICACION.md`).

## 8. Anti-abuso

- [ ] App Check (o equivalente del stack) activo antes de producción, o `N/A` + motivo.
- [ ] Límite de intentos en login y en endpoints de escritura.
- [ ] Sin demos, seeds visibles ni atajos de QA en UI de producción (`docs/ACTOR_UX_UI.md`).

## 9. Registro de riesgos aceptados

| Riesgo | Probabilidad | Impacto | Mitigación | Aceptado por | Fecha |
|---|---|---|---|---|---|
| _(pendiente)_ | alta/media/baja | alto/medio/bajo | _(pendiente)_ | _(pendiente)_ | _(pendiente)_ |
| _(pendiente)_ | | | | | |

Riesgo sin “Aceptado por” no está aceptado: está abierto.

## 10. Checklist antes de staging (10 puntos)

- [ ] 1. Cero secretos en el repo y en el historial.
- [ ] 2. `.env.example` al día; variables reales solo en CI/local.
- [ ] 3. Claves privilegiadas ausentes del cliente y del artefacto.
- [ ] 4. Reglas/RLS con casos positivos **y** negativos en PASS.
- [ ] 5. Matriz `puedeAbrir` respetada en navegación y en datos.
- [ ] 6. Reglas de Storage probadas (o `N/A` + motivo).
- [ ] 7. Todo el tráfico por HTTPS; sin endpoints de depuración.
- [ ] 8. Dependencias revisadas y analyze/lint verde en CI.
- [ ] 9. Anti-abuso activo (o `N/A` + motivo).
- [ ] 10. Tabla de riesgos firmada (responsable + fecha) y evidencia en `docs/evidencias/REGISTRO.md`.
