# Expediente Funcional — VetET (`CG.specify`)

## Escenarios Críticos (Given / When / Then)

1. **Onboarding Multi-Clínica**
   - *Given* un usuario autenticado sin clínica asignada,
   - *When* elige "Crear clínica" y completa Nombre, NIT y Teléfono,
   - *Then* se crea la clínica con prueba de 7 días y el usuario queda como Administrador.

2. **Consulta Offline-First en 4 Pasos**
   - *Given* un Veterinario en campo sin conexión a internet,
   - *When* completa Diagnóstico, Diagrama anatómico con foto, Cotización y Firma digital,
   - *Then* la consulta se guarda en Drift con estado `Pendiente de envío` y folio temporal, y se sincroniza automáticamente al recuperar la red.

3. **Inmutabilidad Post-Firma**
   - *Given* una consulta firmada con folio `INF-AAAAMMDD-XXXX`,
   - *When* un usuario intenta modificar el diagnóstico o cotización,
   - *Then* el sistema bloquea la edición y solo permite agregar una **nota aclaratoria** fechada.

4. **Asistencia IA Degradada con Gracia**
   - *Given* un Veterinario consultando el módulo `VetAnatomia-OpenAI` sin conexión,
   - *When* solicita apoyo anatómico,
   - *Then* la app informa que requiere conexión sin bloquear el flujo principal de la consulta.
