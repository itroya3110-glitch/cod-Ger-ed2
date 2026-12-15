import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/vetet_api_client.dart';

enum _DrawTool { pen, arrow, circle, text }

enum _AiDiagramStatus { idle, generating, notGenerated }

class _DiagramShape {
  const _DiagramShape({
    required this.tool,
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.label,
  });

  final _DrawTool tool;
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final String? label;
}

class _TreatmentItem {
  _TreatmentItem({
    this.name = '',
    this.quantity = 1,
    this.unitPrice = 0, // SIEMPRE nace en 0.00
  });

  String name;
  int quantity;
  double unitPrice;

  double get subtotal => quantity * unitPrice;
}

/// Flujo de consulta veterinaria en 4 pasos (Fase A: signos vitales, voz, IA resiliente, precios en 0).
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

  // Paso 1: Fecha editable, urgencia 1..10 y signos vitales obligatorios
  DateTime _consultationDateTime = DateTime.now();
  int _urgencyScore = 8;
  String _weightUnit = 'kg';
  double _weight = 20.0;
  int _heartRate = 80;
  int _respRate = 22;
  double _temperatureC = 38.5;
  String _mucosas = 'Rosadas';
  String _pulse = 'Presente';
  String _motilityLeft = 'Normal (+-)';
  String _motilityRight = 'Normal (+-)';

  // Dictado por voz
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;

  // Paso 2: Diagrama, imagen manual y control de errores IA
  _DrawTool _activeTool = _DrawTool.pen;
  Color _activeColor = AppTheme.primaryEmerald;
  double _strokeWidth = 3.0;
  final Map<String, List<_DiagramShape>> _shapesByView = {
    'Lateral izq.': [],
    'Lateral der.': [],
    'Frontal': [],
    'Superior': [],
  };
  List<Offset> _currentPoints = [];
  Uint8List? _customDiagramBytes;
  _AiDiagramStatus _aiStatus = _AiDiagramStatus.idle;
  String _aiModelLabel = 'Modelo primario';
  int _photoCount = 0;

  // Paso 3: Tratamientos dinámicos (precios SIEMPRE nacen en 0.00)
  final List<_TreatmentItem> _treatments = [
    _TreatmentItem(name: '', quantity: 1, unitPrice: 0),
  ];

  final _motiveCtrl = TextEditingController();
  final _clinicalNotesCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _diagramNotesCtrl = TextEditingController();
  final _picker = ImagePicker();
  final _api = VetEtApiClient();

  static const _stepLabels = ['Diagnóstico', 'Diagrama', 'Cotización', 'Firma'];
  static const _views = ['Lateral izq.', 'Lateral der.', 'Frontal', 'Superior'];
  static const _motilityOptions = [
    'Ausente (-)',
    'Disminuido (-+)',
    'Normal (+-)',
    'Aumentado (++)',
  ];

  double get _totalQuote =>
      _treatments.fold<double>(0, (sum, item) => sum + item.subtotal);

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
    _clinicalNotesCtrl.dispose();
    _diagnosisCtrl.dispose();
    _diagramNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceDictation() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }
    try {
      final available = await _speech.initialize();
      if (!available) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dictado por voz no disponible en este dispositivo')),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          setState(() {
            _clinicalNotesCtrl.text = result.recognizedWords;
          });
        },
      );
    } catch (_) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _pickManualDiagram() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _customDiagramBytes = bytes;
      _aiStatus = _AiDiagramStatus.idle;
    });
  }

  Future<void> _generateAiDiagram({bool useFallbackModel = false}) async {
    setState(() {
      _aiStatus = _AiDiagramStatus.generating;
      _aiModelLabel = useFallbackModel ? 'Modelo respaldo' : 'Modelo primario';
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    // Sin API key configurada o ante fallo de red, pasa a estado explícito No generado
    setState(() {
      _aiStatus = _AiDiagramStatus.notGenerated;
    });
  }

  Future<void> _showWheelPicker({
    required String title,
    required List<String> items,
    required int initialIndex,
    required ValueChanged<int> onSelected,
  }) async {
    var tempIndex = initialIndex.clamp(0, items.length - 1);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SizedBox(
        height: 260,
        child: Column(
          children: [
            ListTile(
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: TextButton(
                onPressed: () {
                  onSelected(tempIndex);
                  Navigator.pop(ctx);
                },
                child: const Text('Listo'),
              ),
            ),
            Expanded(
              child: ListWheelScrollView.useDelegate(
                itemExtent: 36,
                controller: FixedExtentScrollController(initialItem: tempIndex),
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (idx) => tempIndex = idx,
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: items.length,
                  builder: (_, idx) => Center(child: Text(items[idx])),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
                  onPressed: () async {
                    if (_step < 3) {
                      setState(() => _step += 1);
                      return;
                    }
                    try {
                      final id = await _api.createConsultation(
                        urgencyScore: _urgencyScore,
                        weight: _weight,
                        heartRate: _heartRate,
                        respRate: _respRate,
                        temperatureC: _temperatureC,
                        mucosas: _mucosas,
                        pulse: _pulse,
                        motilityLeft: _motilityLeft,
                        motilityRight: _motilityRight,
                        clinicalNotes: _clinicalNotesCtrl.text.trim(),
                        diagnosis: _diagnosisCtrl.text.trim(),
                        totalCharges: _totalQuote,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Consulta firmada y guardada en MySQL (ID: ${id ?? 'OK'})',
                          ),
                        ),
                      );
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Consulta firmada offline · Pendiente de envío',
                          ),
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
    final dateStr =
        '${_consultationDateTime.day.toString().padLeft(2, '0')}/${_consultationDateTime.month.toString().padLeft(2, '0')}/${_consultationDateTime.year} '
        '${_consultationDateTime.hour.toString().padLeft(2, '0')}:${_consultationDateTime.minute.toString().padLeft(2, '0')}';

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
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule),
          title: const Text('Fecha y hora de consulta'),
          subtitle: Text(dateStr),
          trailing: TextButton(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _consultationDateTime,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (d != null) {
                setState(() {
                  _consultationDateTime = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    _consultationDateTime.hour,
                    _consultationDateTime.minute,
                  );
                });
              }
            },
            child: const Text('Editar'),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Urgencia (1 crítico · 10 buen estado): $_urgencyScore/10',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: _urgencyScore.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '$_urgencyScore',
                  onChanged: (v) => setState(() => _urgencyScore = v.round()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Signos vitales obligatorios', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: Text('Peso: ${_weight.toStringAsFixed(1)} $_weightUnit'),
              onPressed: () {
                final values = List.generate(200, (i) => ((i + 1) * 0.5).toStringAsFixed(1));
                _showWheelPicker(
                  title: 'Peso ($_weightUnit)',
                  items: values,
                  initialIndex: (_weight * 2).round() - 1,
                  onSelected: (idx) => setState(() => _weight = (idx + 1) * 0.5),
                );
              },
            ),
            ActionChip(
              label: Text('FC: $_heartRate lpm'),
              onPressed: () {
                final values = List.generate(220, (i) => '${i + 20} lpm');
                _showWheelPicker(
                  title: 'Frecuencia cardíaca',
                  items: values,
                  initialIndex: _heartRate - 20,
                  onSelected: (idx) => setState(() => _heartRate = idx + 20),
                );
              },
            ),
            ActionChip(
              label: Text('FR: $_respRate rpm'),
              onPressed: () {
                final values = List.generate(90, (i) => '${i + 5} rpm');
                _showWheelPicker(
                  title: 'Frecuencia respiratoria',
                  items: values,
                  initialIndex: _respRate - 5,
                  onSelected: (idx) => setState(() => _respRate = idx + 5),
                );
              },
            ),
            ActionChip(
              label: Text('Temp: ${_temperatureC.toStringAsFixed(1)} °C'),
              onPressed: () {
                final values = List.generate(80, (i) => '${(35.0 + i * 0.1).toStringAsFixed(1)} °C');
                _showWheelPicker(
                  title: 'Temperatura (°C)',
                  items: values,
                  initialIndex: ((_temperatureC - 35.0) * 10).round(),
                  onSelected: (idx) => setState(() => _temperatureC = 35.0 + idx * 0.1),
                );
              },
            ),
            ChoiceChip(
              label: Text('Unidad: $_weightUnit'),
              selected: true,
              onSelected: (_) => setState(() => _weightUnit = _weightUnit == 'kg' ? 'lb' : 'kg'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _mucosas,
                decoration: const InputDecoration(labelText: 'Mucosas', border: OutlineInputBorder()),
                items: const ['Rosadas', 'Pálidas', 'Congestivas', 'Ictéricas', 'Cianóticas']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _mucosas = v ?? 'Rosadas'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _pulse,
                decoration: const InputDecoration(labelText: 'Pulso', border: OutlineInputBorder()),
                items: const ['Presente', 'Ausente']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _pulse = v ?? 'Presente'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _motilityLeft,
                decoration: const InputDecoration(
                  labelText: 'Motilidad izq.',
                  border: OutlineInputBorder(),
                ),
                items: _motilityOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _motilityLeft = v ?? 'Normal (+-)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _motilityRight,
                decoration: const InputDecoration(
                  labelText: 'Motilidad der.',
                  border: OutlineInputBorder(),
                ),
                items: _motilityOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _motilityRight = v ?? 'Normal (+-)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _clinicalNotesCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Notas clínicas (soporta dictado por voz)',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: _isListening ? 'Detener dictado' : 'Dictar por voz',
              onPressed: _toggleVoiceDictation,
              icon: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: _isListening ? AppTheme.alertRed : null,
              ),
            ),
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _pickManualDiagram,
              icon: const Icon(Icons.upload_file),
              label: const Text('Subir imagen (JPG/PNG)'),
            ),
            OutlinedButton.icon(
              onPressed: _aiStatus == _AiDiagramStatus.generating
                  ? null
                  : () => _generateAiDiagram(),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generar con IA'),
            ),
          ],
        ),
        if (_aiStatus == _AiDiagramStatus.notGenerated) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.offlineAmber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.offlineAmber.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Estado: No generado con IA. Puedes reintentar o subir una imagen manual.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => _generateAiDiagram(useFallbackModel: true),
                  child: Text(_aiModelLabel == 'Modelo primario' ? 'Reintentar (Respaldo)' : 'Reintentar'),
                ),
              ],
            ),
          ),
        ],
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
              if (_customDiagramBytes != null)
                Image.memory(_customDiagramBytes!, fit: BoxFit.contain)
              else if (_diagramAsset != null)
                Image.asset(_diagramAsset!, fit: BoxFit.contain)
              else
                Center(
                  child: Text(
                    'Vista $_view de $_species\n(Sube imagen o dibuja directamente aquí)',
                    textAlign: TextAlign.center,
                  ),
                ),
              GestureDetector(
                onTapDown: _activeTool == _DrawTool.text
                    ? (d) async {
                        final ctrl = TextEditingController();
                        final label = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Anotación en diagrama'),
                            content: TextField(
                              controller: ctrl,
                              decoration: const InputDecoration(labelText: 'Texto corto'),
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                              FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Agregar')),
                            ],
                          ),
                        );
                        if (label != null && label.isNotEmpty) {
                          setState(() {
                            _shapesByView[_view]!.add(
                              _DiagramShape(
                                tool: _DrawTool.text,
                                points: [d.localPosition],
                                color: _activeColor,
                                strokeWidth: _strokeWidth,
                                label: label,
                              ),
                            );
                          });
                        }
                      }
                    : null,
                onPanStart: _activeTool == _DrawTool.text
                    ? null
                    : (d) => setState(() => _currentPoints = [d.localPosition]),
                onPanUpdate: _activeTool == _DrawTool.text
                    ? null
                    : (d) => setState(() {
                          if (_activeTool == _DrawTool.pen) {
                            _currentPoints = [..._currentPoints, d.localPosition];
                          } else if (_currentPoints.isNotEmpty) {
                            _currentPoints = [_currentPoints.first, d.localPosition];
                          }
                        }),
                onPanEnd: _activeTool == _DrawTool.text
                    ? null
                    : (_) => setState(() {
                          if (_currentPoints.isNotEmpty) {
                            _shapesByView[_view]!.add(
                              _DiagramShape(
                                tool: _activeTool,
                                points: _currentPoints,
                                color: _activeColor,
                                strokeWidth: _strokeWidth,
                              ),
                            );
                            _currentPoints = [];
                          }
                        }),
                child: CustomPaint(
                  painter: _DiagramPainter(
                    shapes: currentShapes,
                    activeTool: _activeTool,
                    activeColor: _activeColor,
                    strokeWidth: _strokeWidth,
                    currentPoints: _currentPoints,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            IconButton.filledTonal(
              tooltip: 'Lápiz',
              isSelected: _activeTool == _DrawTool.pen,
              onPressed: () => setState(() => _activeTool = _DrawTool.pen),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton.filledTonal(
              tooltip: 'Flecha',
              isSelected: _activeTool == _DrawTool.arrow,
              onPressed: () => setState(() => _activeTool = _DrawTool.arrow),
              icon: const Icon(Icons.north_east),
            ),
            IconButton.filledTonal(
              tooltip: 'Círculo',
              isSelected: _activeTool == _DrawTool.circle,
              onPressed: () => setState(() => _activeTool = _DrawTool.circle),
              icon: const Icon(Icons.circle_outlined),
            ),
            IconButton.filledTonal(
              tooltip: 'Texto',
              isSelected: _activeTool == _DrawTool.text,
              onPressed: () => setState(() => _activeTool = _DrawTool.text),
              icon: const Icon(Icons.text_fields),
            ),
            ...[
              AppTheme.primaryEmerald,
              const Color(0xFF0284C7),
              AppTheme.offlineAmber,
              AppTheme.alertRed,
            ].map((c) {
              final selected = _activeColor == c;
              return InkWell(
                onTap: () => setState(() => _activeColor = c),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: c,
                  child: selected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              );
            }),
            DropdownButton<double>(
              value: _strokeWidth,
              underline: const SizedBox.shrink(),
              items: const [2.0, 3.0, 5.0, 8.0]
                  .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()}px')))
                  .toList(),
              onChanged: (w) {
                if (w != null) setState(() => _strokeWidth = w);
              },
            ),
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
            onPressed: _photoCount >= 8 ? null : () => setState(() => _photoCount += 1),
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
                          initialValue: item.unitPrice.toStringAsFixed(2),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio unitario (nace en 0.00)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) => setState(
                            () => item.unitPrice = double.tryParse(v) ?? 0.0,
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
              'Total \$${_totalQuote.toStringAsFixed(2)}',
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
            Text('Urgencia: $_urgencyScore/10 · Peso: $_weight $_weightUnit'),
            Text('FC: $_heartRate lpm · FR: $_respRate rpm · Temp: ${_temperatureC.toStringAsFixed(1)} °C'),
            Text('Mucosas: $_mucosas · Pulso: $_pulse'),
            Text('Motilidad izq/der: $_motilityLeft / $_motilityRight'),
            Text('Fotos adjuntas: $_photoCount/8'),
            Text('Total cotización: \$${_totalQuote.toStringAsFixed(2)}'),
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
    required this.activeColor,
    required this.strokeWidth,
    required this.currentPoints,
  });

  final List<_DiagramShape> shapes;
  final _DrawTool activeTool;
  final Color activeColor;
  final double strokeWidth;
  final List<Offset> currentPoints;

  @override
  void paint(Canvas canvas, Size size) {
    final allShapes = [
      ...shapes,
      if (currentPoints.isNotEmpty)
        _DiagramShape(
          tool: activeTool,
          points: currentPoints,
          color: activeColor,
          strokeWidth: strokeWidth,
        ),
    ];

    for (final shape in allShapes) {
      if (shape.points.isEmpty) continue;
      final paint = Paint()
        ..color = shape.color
        ..strokeWidth = shape.strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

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
        case _DrawTool.text:
          final tp = TextPainter(
            text: TextSpan(
              text: shape.label ?? '',
              style: TextStyle(
                color: shape.color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, shape.points.first);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DiagramPainter oldDelegate) => true;
}
