import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';

/// Pantalla 3 (Stitch): Ficha del paciente con alertas, vacunas e historial.
class PatientDetailScreen extends StatelessWidget {
  const PatientDetailScreen({super.key, this.patient});

  final Map<String, dynamic>? patient;

  @override
  Widget build(BuildContext context) {
    final name = (patient?['nombre'] as String?) ?? 'Luna';
    final species = (patient?['especie'] as String?) ?? 'Felino';
    final breed = (patient?['raza'] as String?) ?? 'Siamés';
    final tutorName = (patient?['tutor_name'] as String?) ?? 'Jhonny Gallego';
    final weight = patient?['peso_actual']?.toString() ?? '4.2';
    final sex = (patient?['sexo'] as String?) ?? 'Hembra';
    final notes = (patient?['caracteristicas'] as String?)?.trim() ?? '';
    final alertText = notes.isNotEmpty
        ? 'Alerta / Características: $notes'
        : 'Alerta médica: Alergia reportada a penicilinas.';

    return Scaffold(
      appBar: AppBar(title: Text('Ficha · $name')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.pets)),
              title: Text('$name · $species${breed.isNotEmpty ? ' ($breed)' : ''}'),
              subtitle: Text('Tutor: $tutorName · Sexo: $sex · Peso: $weight kg'),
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
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppTheme.alertRed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alertText,
                    style: const TextStyle(fontWeight: FontWeight.w600),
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
