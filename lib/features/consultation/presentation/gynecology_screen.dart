import 'package:material_ui/material_ui.dart';

/// Módulo Fase C: Ginecología y Reproducción (preñez, concepción y ascendencia).
class GynecologyScreen extends StatefulWidget {
  const GynecologyScreen({super.key});

  @override
  State<GynecologyScreen> createState() => _GynecologyScreenState();
}

class _GynecologyScreenState extends State<GynecologyScreen> {
  bool _isPregnant = false;
  String _conceptionMethod = 'Monta natural';
  final _sireCtrl = TextEditingController();
  final _uterineNotesCtrl = TextEditingController();

  @override
  void dispose() {
    _sireCtrl.dispose();
    _uterineNotesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ginecología y Reproducción')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Estado de preñez'),
            subtitle: Text(_isPregnant ? 'Gestante' : 'No gestante'),
            value: _isPregnant,
            onChanged: (v) => setState(() => _isPregnant = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _conceptionMethod,
            decoration: const InputDecoration(
              labelText: 'Método de concepción',
              border: OutlineInputBorder(),
            ),
            items: const [
              'Monta natural',
              'Inseminación artificial',
              'Transferencia de embriones',
            ].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (v) => setState(() => _conceptionMethod = v ?? 'Monta natural'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sireCtrl,
            decoration: InputDecoration(
              labelText: _conceptionMethod == 'Monta natural'
                  ? 'Ascendencia / Padre (obligatorio) *'
                  : 'Ascendencia / Padre (opcional)',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _uterineNotesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Cuidado uterino / Observaciones',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (_conceptionMethod == 'Monta natural' && _sireCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa la ascendencia/padre para monta natural.')),
                );
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Registro reproductivo guardado')),
              );
            },
            child: const Text('Guardar registro reproductivo'),
          ),
        ],
      ),
    );
  }
}
