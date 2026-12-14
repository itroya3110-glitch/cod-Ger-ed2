import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

enum ToothState { healthy, fracture, sharpPoint, extracted, treated }

/// Módulo Fase C: Odontograma interactivo numerado (clave para odontología equina y general).
class OdontogramScreen extends StatefulWidget {
  const OdontogramScreen({super.key});

  @override
  State<OdontogramScreen> createState() => _OdontogramScreenState();
}

class _OdontogramScreenState extends State<OdontogramScreen> {
  ToothState _selectedBrush = ToothState.sharpPoint;
  final Map<int, ToothState> _teeth = {};
  final Map<int, String> _toothNotes = {};

  static const _groups = [
    ('Incisivos (101–103 / 201–203)', [103, 102, 101, 201, 202, 203]),
    ('Caninos (104 / 204)', [104, 204]),
    ('Premolares sup. (106–108 / 206–208)', [108, 107, 106, 206, 207, 208]),
    ('Molares sup. (109–111 / 209–211)', [111, 110, 109, 209, 210, 211]),
    ('Inferiores (301–311 / 401–411)', [403, 402, 401, 301, 302, 303, 406, 407, 408, 306, 307, 308]),
  ];

  Color _colorFor(ToothState state) {
    return switch (state) {
      ToothState.healthy => Colors.grey.shade200,
      ToothState.fracture => AppTheme.alertRed.withValues(alpha: 0.25),
      ToothState.sharpPoint => AppTheme.offlineAmber.withValues(alpha: 0.25),
      ToothState.extracted => Colors.grey.shade500,
      ToothState.treated => AppTheme.primaryEmerald.withValues(alpha: 0.25),
    };
  }

  String _labelFor(ToothState state) {
    return switch (state) {
      ToothState.healthy => 'Sano',
      ToothState.fracture => 'Fractura',
      ToothState.sharpPoint => 'Punta / Desgaste',
      ToothState.extracted => 'Extraído',
      ToothState.treated => 'Tratado',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Odontograma Numerado')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Estado a aplicar:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ToothState.values.map((s) {
              return ChoiceChip(
                label: Text(_labelFor(s)),
                selected: _selectedBrush == s,
                onSelected: (_) => setState(() => _selectedBrush = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          ..._groups.map((g) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(g.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: g.$2.map((toothNumber) {
                        final st = _teeth[toothNumber] ?? ToothState.healthy;
                        final extracted = st == ToothState.extracted;
                        return InkWell(
                          onTap: () => setState(() => _teeth[toothNumber] = _selectedBrush),
                          onLongPress: () => _editToothNote(toothNumber),
                          child: Container(
                            width: 54,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _colorFor(st),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade500),
                            ),
                            child: Text(
                              '$toothNumber',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: extracted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),
          Text(
            'Tip: Toca una pieza para marcarla; mantén presionado para agregar nota (${_toothNotes.length} notas).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Future<void> _editToothNote(int toothNumber) async {
    final ctrl = TextEditingController(text: _toothNotes[toothNumber] ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Nota pieza $toothNumber'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Observación')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              setState(() => _toothNotes[toothNumber] = ctrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
