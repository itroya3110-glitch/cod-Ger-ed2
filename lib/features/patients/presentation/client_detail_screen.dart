import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/network/vetet_api_client.dart';

/// Pantalla de detalle del Cliente: muestra sus datos y todas sus mascotas/animales.
class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.client});

  final Map<String, dynamic> client;

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  final _api = VetEtApiClient();
  late List<Map<String, dynamic>> _patients;

  static const _commonSpecies = [
    'Canino',
    'Felino',
    'Equino',
    'Bovino',
    'Conejo',
    'Exótico / Silvestre',
  ];

  @override
  void initState() {
    super.initState();
    final raw = widget.client['patients'] as List<dynamic>? ?? const [];
    _patients = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.client['name'] as String?) ?? 'Cliente';
    final zone = (widget.client['zone'] as String?) ?? 'Zona Norte';
    final phone = (widget.client['phone'] as String?) ?? '-';
    final email = (widget.client['email'] as String?) ?? '-';
    final address = (widget.client['address'] as String?) ?? '-';
    final document = (widget.client['document'] as String?) ?? '-';

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(child: Text(name.isNotEmpty ? name[0] : 'C')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text('Zona: $zone · Doc/CP: $document'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Tel: $phone · Correo: $email'),
                  if (address.isNotEmpty && address != '-') Text('Dirección: $address'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Animales registrados (${_patients.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _showAddAnimalDialog,
                icon: const Icon(Icons.add),
                label: const Text('Agregar animal'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_patients.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.pets_outlined, size: 40),
                    const SizedBox(height: 8),
                    const Text('Este cliente aún no tiene animales registrados.'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _showAddAnimalDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar primer animal'),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._patients.map((pet) {
              final petName = (pet['nombre'] as String?) ?? 'Mascota';
              final species = (pet['especie'] as String?) ?? '';
              final breed = (pet['raza'] as String?) ?? '';
              final age = (pet['edad_texto'] as String?) ?? '';
              final weight = pet['peso_actual']?.toString() ?? '-';
              final lastTreat = (pet['fecha_ultimo_tratamiento'] as String?) ?? '';
              final condition = pet['condicion_score']?.toString() ?? '8';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(child: Icon(Icons.pets)),
                        title: Text('$petName · $species${breed.isNotEmpty ? ' ($breed)' : ''}'),
                        subtitle: Text(
                          'Peso: $weight kg${age.isNotEmpty ? ' · Edad: $age' : ''}'
                          '${lastTreat.isNotEmpty ? '\nÚltimo tratamiento: $lastTreat' : ''}',
                        ),
                        trailing: Chip(label: Text('Cond. $condition/10')),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => context.push(
                              AppRoutes.patientDetail,
                              extra: {...pet, 'tutor_name': name},
                            ),
                            icon: const Icon(Icons.badge_outlined, size: 18),
                            label: const Text('Ver ficha'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: () => context.push(AppRoutes.consultation),
                            icon: const Icon(Icons.medical_services_outlined, size: 18),
                            label: const Text('Nueva consulta'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAnimalDialog,
        icon: const Icon(Icons.add),
        label: const Text('Agregar otro animal'),
      ),
    );
  }

  Future<void> _showAddAnimalDialog() async {
    final nameCtrl = TextEditingController();
    final speciesCtrl = TextEditingController(text: 'Canino');
    final breedCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final weightCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String sex = 'Macho';
    double conditionScore = 8;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('Nuevo animal de ${widget.client['name'] ?? 'Cliente'}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre del animal *')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _commonSpecies.contains(speciesCtrl.text) ? speciesCtrl.text : 'Canino',
                  decoration: const InputDecoration(labelText: 'Especie rápida'),
                  items: _commonSpecies.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) {
                    if (v != null) speciesCtrl.text = v;
                  },
                ),
                TextField(
                  controller: speciesCtrl,
                  decoration: const InputDecoration(labelText: 'Especie (editable: jirafa, tigre, etc.)'),
                ),
                TextField(controller: breedCtrl, decoration: const InputDecoration(labelText: 'Raza')),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: sex,
                        decoration: const InputDecoration(labelText: 'Sexo'),
                        items: const [
                          DropdownMenuItem(value: 'Macho', child: Text('Macho')),
                          DropdownMenuItem(value: 'Hembra', child: Text('Hembra')),
                        ],
                        onChanged: (v) => setModalState(() => sex = v ?? 'Macho'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'Edad')),
                    ),
                  ],
                ),
                TextField(
                  controller: weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Peso (kg)'),
                ),
                const SizedBox(height: 8),
                Text('Condición / Urgencia inicial: ${conditionScore.round()}/10'),
                Slider(
                  value: conditionScore,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '${conditionScore.round()}',
                  onChanged: (v) => setModalState(() => conditionScore = v),
                ),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Alergias / características'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final petName = nameCtrl.text.trim();
                final sp = speciesCtrl.text.trim();
                if (petName.isEmpty || sp.isEmpty) return;
                final weight = double.tryParse(weightCtrl.text.trim().replaceAll(',', '.'));
                final tutorId = (widget.client['id'] as String?) ?? '';
                final record = <String, dynamic>{
                  'tutor_id': tutorId,
                  'nombre': petName,
                  'especie': sp,
                  'raza': breedCtrl.text.trim(),
                  'sexo': sex,
                  'edad_texto': ageCtrl.text.trim(),
                  'peso_actual': weight?.toString() ?? '-',
                  'caracteristicas': notesCtrl.text.trim(),
                  'condicion_score': conditionScore.round(),
                };
                setState(() => _patients.insert(0, record));
                Navigator.pop(ctx);
                try {
                  final id = await _api.createPatient(
                    tutorId: tutorId,
                    name: petName,
                    species: sp,
                    breed: breedCtrl.text.trim(),
                    sex: sex,
                    ageText: ageCtrl.text.trim(),
                    weight: weight,
                    notes: notesCtrl.text.trim(),
                  );
                  if (id != null) record['id'] = id;
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Animal guardado en MySQL')),
                    );
                  }
                } catch (_) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Guardado local (sin conexión)')),
                    );
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
