import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

/// Flujo de consulta veterinaria en 4 pasos (100% offline-first).
class ConsultationWizardScreen extends StatefulWidget {
  const ConsultationWizardScreen({super.key});

  @override
  State<ConsultationWizardScreen> createState() => _ConsultationWizardScreenState();
}

class _ConsultationWizardScreenState extends State<ConsultationWizardScreen> {
  int _step = 0;
  String _species = 'Canino';
  String _diagnosisType = 'Presuntivo';
  final _motiveCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController(text: 'Antibiótico');
  final _priceCtrl = TextEditingController(text: '18000');

  @override
  void dispose() {
    _motiveCtrl.dispose();
    _diagnosisCtrl.dispose();
    _treatmentCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta (Borrador)'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.offlineAmber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Guardado local',
              style: TextStyle(fontSize: 12, color: AppTheme.offlineAmber),
            ),
          ),
        ],
      ),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 3) {
            setState(() => _step += 1);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Consulta firmada · Folio INF-20261213-0001 (Pendiente de envío)'),
              ),
            );
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step -= 1);
        },
        steps: [
          Step(
            title: const Text('1. Diagnóstico'),
            isActive: _step >= 0,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _species,
                  decoration: const InputDecoration(labelText: 'Especie', border: OutlineInputBorder()),
                  items: const ['Canino', 'Felino', 'Equino', 'Bovino']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _species = v ?? 'Canino'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _motiveCtrl,
                  decoration: const InputDecoration(labelText: 'Motivo de consulta *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _diagnosisCtrl,
                  decoration: const InputDecoration(labelText: 'Diagnóstico *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Presuntivo', label: Text('Presuntivo')),
                    ButtonSegment(value: 'Definitivo', label: Text('Definitivo')),
                  ],
                  selected: {_diagnosisType},
                  onSelectionChanged: (s) => setState(() => _diagnosisType = s.first),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('2. Diagrama anatómico'),
            isActive: _step >= 1,
            content: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text('Lienzo anatómico ($_species · Lateral izq / Frontal / Sup)'),
              ),
            ),
          ),
          Step(
            title: const Text('3. Cotización'),
            isActive: _step >= 2,
            content: Column(
              children: [
                TextField(
                  controller: _treatmentCtrl,
                  decoration: const InputDecoration(labelText: 'Tratamiento', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('4. Firma e Informe'),
            isActive: _step >= 3,
            content: const Text(
              'Al firmar se genera el folio INF-AAAAMMDD-XXXX y la consulta queda inmutable '
              '(correcciones solo por nota aclaratoria). Listo para PDF y ticket 58 mm.',
            ),
          ),
        ],
      ),
    );
  }
}
