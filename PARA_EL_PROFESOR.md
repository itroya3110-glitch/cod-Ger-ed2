# Para quien mantiene el kit

Cómo se distribuye y se actualiza **Código Germinación**. Esto no es documentación de una app: es mantenimiento del molde.

## Distribuir

1. Comprobar que `KIT_VERSION.md` tiene la versión correcta y una línea en el historial.
2. Vaciar de datos de proyecto: `PROJECT_PROFILE.md`, `TASKS.md`, `CHECKLIST.md`, `BITACORA_DESARROLLO.md`, `evidencias/REGISTRO.md`, `AUDITORIA_VISUAL.md` y `EXPEDIENTE_TECNICO.md` van con `_(pendiente)_`, sin nombres de clientes ni rutas reales.
3. Comprobar que no hay secretos: `.env` fuera, solo `.env.example` con marcadores.
4. Comprimir la carpeta completa (incluye `.cursor/`, `docs/`, `scripts/`, `.github/`) y redistribuir.

## Actualizar el molde

- Un roce del molde se anota en `docs/DEUDA_CODIGO_GERMINACION.md` (no en lecciones).
- Un patrón de error de una app se anota en `docs/LECCIONES_APRENDIDAS.md` (regla `13`), sin nombre de app.
- Si el cambio afecta a la puerta DONE, se edita **solo** `docs/RECETA_MENOS_REWORK.md`: el resto la referencia. Si encuentras la tabla copiada en otro archivo, es un error a corregir.
- Toda versión nueva sube `KIT_VERSION.md` y cierra los ítems de deuda que resuelva.

## Qué revisar antes de dar una versión por buena

- [ ] Ningún documento enlaza a un archivo que no existe.
- [ ] Ninguna regla cita un número de regla inexistente.
- [ ] La puerta DONE aparece una sola vez.
- [ ] `scripts/registro.ps1` corre y escribe la fila.
- [ ] Ningún nombre propio de cliente, persona o app en ningún archivo.
