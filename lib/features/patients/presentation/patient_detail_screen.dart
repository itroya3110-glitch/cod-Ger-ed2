import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';

/// Pantalla 3 (Stitch): Ficha del paciente con alertas, vacunas e historial.
class PatientDetailScreen extends StatelessWidget {
  const PatientDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ficha del Paciente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.pets)),
              title: const Text('Luna · Felino (Siamés)'),
              subtitle: const Text('Tutor: Jhonny Gallego · Peso: 4.2 kg'),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.alertRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.alertRed.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppTheme.alertRed),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Alerta médica: Alergia reportada a penicilinas.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Vacunas', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.vaccines_outlined),
                    title: Text('Rabia'),
                    subtitle: Text('Aplicada 08/12/2026 · Próxima 10/12/2026 · Lote 655458'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.reportPreview),
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Certificado de vacunación'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.consultation),
          icon: const Icon(Icons.add),
          label: const Text('Nueva consulta'),
        ),
      ),
    );
  }
}
