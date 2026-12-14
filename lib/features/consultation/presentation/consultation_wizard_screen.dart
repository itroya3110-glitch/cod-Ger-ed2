import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

enum _DrawTool { pen, arrow, circle }

class _DiagramShape {
  const _DiagramShape({
    required this.tool,
    required this.points,
  });

  final _DrawTool tool;
  final List<Offset> points;
}

class _TreatmentItem {
  _TreatmentItem({
    this.name = '',
    this.quantity = 1,
    this.unitPrice = 0,
  });

  String name;
  int quantity;
  int unitPrice;

  int get subtotal => quantity * unitPrice;
}

/// Flujo de consulta veterinaria en 4 pasos (estilo VetSaaS / Veterinaria-1.0.11).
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

  // Paso 1: Chequeo 0..5
  final Map<String, int?> _scores = {
    'Estado de ánimo y alerta': 3,
    'Condición corporal': 2,
    'Hidratación y mucosas': 3,
    'Frecuencia cardíaca y respiratoria': 3,
    'Pelaje y piel': 3,
  };

  // Paso 2: Trazos independientes por vista
  _DrawTool _activeTool = _DrawTool.pen;
  final Map<String, List<_DiagramShape>> _shapesByView = {
    'Lateral izq.': [],
    'Lateral der.': [],
    'Frontal': [],
    'Superior': [],
  };
  List<Offset> _currentPoints = [];
  int _photoCount = 0;

  // Paso 3: Tratamientos dinámicos
  final List<_TreatmentItem> _treatments = [
    _TreatmentItem(name: 'Antibiótico', quantity: 1, unitPrice: 18000),
  ];

  final _motiveCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _diagramNotesCtrl = TextEditingController();

  static const _stepLabels = ['Diagnóstico', 'Diagrama', 'Cotización', 'Firma'];
  static const _views = ['Lateral izq.', 'Lateral der.', 'Frontal', 'Superior'];

  int get _totalScore =>
      _scores.values.fold<int>(0, (sum, v) => sum + (v ?? 0));

  String get _generalStatus {
    final s = _totalScore;
    if (s <= 12) return 'Crítico';
    if (s <= 18) return 'Regular';
    return 'Estable';
  }

  int get _totalQuote =>
      _treatments.fold<int>(0, (sum, item) => sum + item.subtotal);

  String? get _diagramAsset {
    switch (_species) {
      case 'Canino':
        if (_view == 'Frontal') return 'assets/diagramas/perro_frontal.jpg';
        if (_view == 'Lateral izq.') {
          return 'assets/diagramas/perro_lateral_izquierda.jpg';
        }
        return null;
      case 'Equino':
        if (_view == 'Lateral izq.') {
          return 'assets/diagramas/equino_lateral_izquierda.jpg';
        }
        return null;
      case 'Bovino':
        if (_view == 'Superior') return 'assets/diagramas/bovino_superior.jpg';
        return null;
      default:
        return null;
    }
  }

  @override
  void dispose() {
    _motiveCtrl.dispose();
    _diagnosisCtrl.dispose();
    _diagramNotesCtrl.dispose();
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
              'Pendiente de envío',
              style: TextStyle(fontSize: 12, color: AppTheme.offlineAmber),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: Row(
              children: List.generate(4, (index) {
                final active = index == _step;
                final done = index < _step;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _step = index),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: active || done
                              ? AppTheme.primaryEmerald
                              : Colors.grey.shade400,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _stepLabels[index],
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: active ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: _buildStepBody(),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Borrador guardado localmente')),
                    );
                  },
                  child: const Text('Guardar borrador'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (_step < 3) {
                      setState(() => _step += 1);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Consulta firmada · Folio INF-20261214-0001'),
                        ),
                      );
                    }
                  },
                  child: Text(_step < 3 ? 'Siguiente' : 'Finalizar y firmar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    switch (_step) {
      case 0:
        return _buildDiagnosisStep();
      case 1:
        return _buildDiagramStep();
      case 2:
        return _buildQuoteStep();
      default:
        return _buildSummaryStep();
    }
  }

  Widget _buildDiagnosisStep() {
    return Column(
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
        const SizedBox(height: 12),
        ..._scores.entries.map((entry) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (val) {
                      final selected = entry.value == val;
                      return ChoiceChip(
                        label: Text('$val'),
                        selected: selected,
                        onSelected: (_) => setState(() => _scores[entry.key] = val),
                      );
                    }),
                  ),
                ],
              ),
            ),
          );
        }),
        Card(
          color: AppTheme.primaryEmerald.withValues(alpha: 0.08),
          child: ListTile(
            title: Text(
              'Puntaje $_totalScore/25',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Estado general: $_generalStatus'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _motiveCtrl,
          decoration: const InputDecoration(labelText: 'Motivo de consulta *', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _diagnosisCtrl,
          decoration: const InputDecoration(labelText: 'Diagnóstico *', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Presuntivo', label: Text('Presuntivo')),
            ButtonSegment(value: 'Definitivo', label: Text('Definitivo')),
          ],
          selected: {_diagnosisType},
          onSelectionChanged: (s) => setState(() => _diagnosisType = s.first),
        ),
      ],
    );
  }

  Widget _buildDiagramStep() {
    final currentShapes = _shapesByView[_view]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _views.map((v) {
              final hasShapes = (_shapesByView[v]?.isNotEmpty ?? false);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(hasShapes ? '$v •' : v),
                  selected: _view == v,
                  onSelected: (_) => setState(() => _view = v),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 280,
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
                    'Vista $_view de $_species\n(Dibuja directamente aquí)',
                    textAlign: TextAlign.center,
                  ),
                ),
              GestureDetector(
                onPanStart: (d) => setState(() => _currentPoints = [d.localPosition]),
                onPanUpdate: (d) => setState(() {
                  if (_activeTool == _DrawTool.pen) {
                    _currentPoints = [..._currentPoints, d.localPosition];
                  } else if (_currentPoints.isNotEmpty) {
                    _currentPoints = [_currentPoints.first, d.localPosition];
                  }
                }),
                onPanEnd: (_) => setState(() {
                  if (_currentPoints.isNotEmpty) {
                    _shapesByView[_view]!.add(
                      _DiagramShape(tool: _activeTool, points: _currentPoints),
                    );
                    _currentPoints = [];
                  }
                }),
                child: CustomPaint(
                  painter: _DiagramPainter(
                    shapes: currentShapes,
                    activeTool: _activeTool,
                    currentPoints: _currentPoints,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: 'Lápiz',
              isSelected: _activeTool == _DrawTool.pen,
              onPressed: () => setState(() => _activeTool = _DrawTool.pen),
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: 'Flecha',
              isSelected: _activeTool == _DrawTool.arrow,
              onPressed: () => setState(() => _activeTool = _DrawTool.arrow),
              icon: const Icon(Icons.north_east),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: 'Círculo',
              isSelected: _activeTool == _DrawTool.circle,
              onPressed: () => setState(() => _activeTool = _DrawTool.circle),
              icon: const Icon(Icons.circle_outlined),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Deshacer',
              onPressed: currentShapes.isEmpty
                  ? null
                  : () => setState(() => currentShapes.removeLast()),
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'Limpiar vista',
              onPressed: () => setState(() {
                currentShapes.clear();
                _currentPoints = [];
              }),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _photoCount >= 8
                ? null
                : () => setState(() => _photoCount += 1),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text('Fotos $_photoCount/8 · Agregar'),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _diagramNotesCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Notas del diagrama',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._treatments.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: item.name,
                          decoration: const InputDecoration(
                            labelText: 'Tratamiento',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) => item.name = v,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Eliminar',
                        onPressed: () => setState(() => _treatments.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton(
                        onPressed: item.quantity <= 1
                            ? null
                            : () => setState(() => item.quantity -= 1),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: () => setState(() => item.quantity += 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: '${item.unitPrice}',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Precio unitario',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) => setState(
                            () => item.unitPrice = int.tryParse(v) ?? 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: () => setState(() => _treatments.add(_TreatmentItem())),
          icon: const Icon(Icons.add),
          label: const Text('Agregar tratamiento'),
        ),
        const SizedBox(height: 12),
        Card(
          color: AppTheme.primaryEmerald.withValues(alpha: 0.08),
          child: ListTile(
            title: Text('${_treatments.length} tratamiento(s)'),
            trailing: Text(
              'Total \$$_totalQuote',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryStep() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen previo a firma',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Divider(),
            Text('Especie: $_species · Diagnóstico: $_diagnosisType'),
            Text('Puntaje clínico: $_totalScore/25 ($_generalStatus)'),
            Text('Fotos adjuntas: $_photoCount/8'),
            Text('Total cotización: \$$_totalQuote'),
            const SizedBox(height: 12),
            const Text(
              'Al firmar se genera el folio INF-AAAAMMDD-XXXX y la consulta queda inmutable '
              '(correcciones solo por nota aclaratoria).',
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagramPainter extends CustomPainter {
  const _DiagramPainter({
    required this.shapes,
    required this.activeTool,
    required this.currentPoints,
  });

  final List<_DiagramShape> shapes;
  final _DrawTool activeTool;
  final List<Offset> currentPoints;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryEmerald
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final allShapes = [
      ...shapes,
      if (currentPoints.isNotEmpty)
        _DiagramShape(tool: activeTool, points: currentPoints),
    ];

    for (final shape in allShapes) {
      if (shape.points.isEmpty) continue;
      switch (shape.tool) {
        case _DrawTool.pen:
          for (var i = 0; i < shape.points.length - 1; i++) {
            canvas.drawLine(shape.points[i], shape.points[i + 1], paint);
          }
        case _DrawTool.arrow:
          if (shape.points.length >= 2) {
            final start = shape.points.first;
            final end = shape.points.last;
            canvas.drawLine(start, end, paint);
            final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
            const headLen = 14.0;
            canvas.drawLine(
              end,
              Offset(
                end.dx - headLen * math.cos(angle - 0.5),
                end.dy - headLen * math.sin(angle - 0.5),
              ),
              paint,
            );
            canvas.drawLine(
              end,
              Offset(
                end.dx - headLen * math.cos(angle + 0.5),
                end.dy - headLen * math.sin(angle + 0.5),
              ),
              paint,
            );
          }
        case _DrawTool.circle:
          if (shape.points.length >= 2) {
            final center = shape.points.first;
            final radius = (shape.points.last - center).distance;
            canvas.drawCircle(center, radius, paint);
          }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DiagramPainter oldDelegate) => true;
}
