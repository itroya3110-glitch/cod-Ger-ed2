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
  String _view = 'Lateral izq.';
  String _diagnosisType = 'Presuntivo';
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  final _motiveCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController(text: 'Antibiótico');
  final _priceCtrl = TextEditingController(text: '18000');

  String? get _diagramAsset {
    switch (_species) {
      case 'Canino':
        return _view == 'Frontal'
            ? 'assets/diagramas/perro_frontal.jpg'
            : 'assets/diagramas/perro_lateral_izquierda.jpg';
      case 'Equino':
        return 'assets/diagramas/equino_lateral_izquierda.jpg';
      case 'Bovino':
        return 'assets/diagramas/bovino_superior.jpg';
      default:
        return null;
    }
  }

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
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_species == 'Canino')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Lateral izq.', label: Text('Lateral izq.')),
                        ButtonSegment(value: 'Frontal', label: Text('Frontal')),
                      ],
                      selected: {_view},
                      onSelectionChanged: (s) => setState(() => _view = s.first),
                    ),
                  ),
                Container(
                  height: 220,
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_diagramAsset != null)
                        Image.asset(_diagramAsset!, fit: BoxFit.contain)
                      else
                        Center(
                          child: Text(
                            'Silueta de $_species (sin imagen en APK base; puedes dibujar aquí)',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      GestureDetector(
                        onPanStart: (d) => setState(() => _currentStroke = [d.localPosition]),
                        onPanUpdate: (d) => setState(() => _currentStroke = [..._currentStroke, d.localPosition]),
                        onPanEnd: (_) => setState(() {
                          if (_currentStroke.isNotEmpty) {
                            _strokes.add(_currentStroke);
                            _currentStroke = [];
                          }
                        }),
                        child: CustomPaint(
                          painter: _DiagramPainter(
                            strokes: _strokes,
                            currentStroke: _currentStroke,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      _strokes.clear();
                      _currentStroke = [];
                    }),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Limpiar trazos'),
                  ),
                ),
              ],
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

class _DiagramPainter extends CustomPainter {
  const _DiagramPainter({
    required this.strokes,
    required this.currentStroke,
  });

  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.alertRed
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in [...strokes, currentStroke]) {
      for (var i = 0; i < stroke.length - 1; i++) {
        canvas.drawLine(stroke[i], stroke[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DiagramPainter oldDelegate) => true;
}
