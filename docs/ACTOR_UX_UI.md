# Actor UX / UI — VetET (`T-UX` + `T-UI`)

## Matriz de Permisos (`puedeAbrir`)

| Pantalla / Módulo | Super Admin | Admin Clínica | Veterinario | Recepción | Auxiliar |
|---|:---:|:---:|:---:|:---:|:---:|
| Login / Onboarding | ☑ | ☑ | ☑ | ☑ | ☑ |
| Home Clínica | ☑ | ☑ | ☑ | ☑ | ☑ |
| Tutores y Pacientes | ☑ | ☑ | ☑ | ☑ | ☑ |
| Consulta 4 Pasos (Crear/Editar) | ☐ | ☐ | ☑ | ☐ | ☑ (borrador) |
| Firmar Consulta (Paso 4) | ☐ | ☐ | ☑ (con licencia) | ☐ | ☐ |
| Informe PDF / Ticket 58 mm | ☑ | ☑ | ☑ | ☑ | ☑ |
| Asistente IA Anatómico | ☐ | ☐ | ☑ | ☐ | ☐ |
| Configuración Clínica / Códigos | ☑ | ☑ | ☐ | ☐ | ☐ |
| Panel SaaS (Multi-clínica) | ☑ | ☐ | ☐ | ☐ | ☐ |

## Pantallas Clave
1. **Login & Onboarding:** Correo/Google + 3 tarjetas (Crear clínica, Tengo código, Solicitar acceso).
2. **Home Clínica:** Especialidades activas, badge de estado de red (`Online` / `Pendiente de envío`), pacientes recientes.
3. **Ficha Paciente:** Alertas médicas, peso, vacunas, certificado, historial.
4. **Consulta 4 Pasos:** Stepper (`Diagnóstico` → `Diagrama` → `Cotización` → `Firma`).
5. **Informe & Ticket 58 mm:** Vista previa PDF, WhatsApp, impresora térmica 58 mm.
