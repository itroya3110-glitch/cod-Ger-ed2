import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';

/// Guía rápida de uso en 4 pasos (inspirada en ClinicaVet Ayuda).
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('1. Especialidades', 'Elige Medicina General (gratuita) u otra especialidad activa desde el inicio.'),
      ('2. Cliente y Paciente', 'Busca o registra al tutor por zona y selecciona o crea su animal.'),
      ('3. Diagnóstico y Diagrama', 'Registra signos vitales con rueditas, dicta notas y marca la zona afectada.'),
      ('4. Cotización y PDF', 'Agrega tratamientos (desde 0.00), firma y genera el informe PDF o ticket 58 mm.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda Rápida — VetET')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...steps.map(
            (s) => Card(
              child: ListTile(
                leading: const Icon(Icons.help_outline),
                title: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(s.$2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.consultation),
            icon: const Icon(Icons.add),
            label: const Text('Nueva consulta'),
          ),
        ],
      ),
    );
  }
}
