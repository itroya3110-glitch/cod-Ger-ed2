import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/network/vetet_api_client.dart';

class _ClientEntry {
  _ClientEntry({
    required this.id,
    required this.name,
    required this.document,
    required this.phone,
    this.email = '',
    this.address = '',
    this.zone = 'Zona Norte',
    List<Map<String, dynamic>>? patientRecords,
  }) : patientRecords = patientRecords ?? [];

  String id;
  final String name;
  final String document;
  final String phone;
  final String email;
  final String address;
  final String zone;
  final List<Map<String, dynamic>> patientRecords;
}

/// Pantalla de Clientes con buscador, alta de tutor y alta de paciente con autocompletado de raza.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _api = VetEtApiClient();
  String _query = '';
  String _selectedZone = 'Todas';
  final List<String> _zones = ['Todas', 'Zona Norte', 'Centro Ecuestre', 'Hacienda El Roble'];

  @override
  void initState() {
    super.initState();
    _loadRemoteTutors();
  }

  Future<void> _loadRemoteTutors() async {
    try {
      final results = await Future.wait([
        _api.fetchTutors(),
        _api.fetchPatients(),
      ]);
      final items = results[0];
      final patients = results[1];
      if (!mounted || items.isEmpty) return;

      final byTutor = <String, List<Map<String, dynamic>>>{};
      for (final p in patients) {
        final tId = (p['tutor_id'] as String?) ?? '';
        byTutor.putIfAbsent(tId, () => []).add(p);
      }

      setState(() {
        _clients
          ..clear()
          ..addAll(
            items.map(
              (m) {
                final id = (m['id'] as String?) ?? '';
                return _ClientEntry(
                  id: id,
                  name: (m['nombre_completo'] as String?) ?? 'Sin nombre',
                  document: (m['codigo_postal'] as String?) ?? '-',
                  phone: (m['telefono'] as String?) ?? '-',
                  email: (m['correo'] as String?) ?? '',
                  address: (m['direccion'] as String?) ?? '',
                  patientRecords: byTutor[id] ?? [],
                );
              },
            ),
          );
      });
    } catch (_) {
      // Mantiene datos locales si no hay conexión
    }
  }

  final List<_ClientEntry> _clients = [
    _ClientEntry(
      id: 'local-1',
      name: 'Elena Soto',
      document: '1500705478',
      phone: '+56 9 6345 6789',
      zone: 'Zona Norte',
      patientRecords: [
        {
          'nombre': 'Luna',
          'especie': 'Felino',
          'raza': 'Siamés',
          'peso_actual': '4.2',
          'sexo': 'Hembra',
          'caracteristicas': 'Alergia reportada a penicilinas.',
        },
      ],
    ),
    _ClientEntry(id: 'local-2', name: 'Diego Rojas', document: '98765432-1', phone: '+56 9 7234 5678', zone: 'Centro Ecuestre'),
    _ClientEntry(id: 'local-3', name: 'Camila Fuentes', document: '12345678-9', phone: '+56 9 8123 4567', zone: 'Hacienda El Roble'),
  ];

  static const Map<String, List<String>> _breedsBySpecies = {
    'Canino': ['Mestizo', 'Labrador Retriever', 'Golden Retriever', 'Pastor Alemán', 'Bulldog Francés', 'Poodle', 'Galgo', 'Chihuahua'],
    'Felino': ['Mestizo', 'Siamés', 'Persa', 'Maine Coon', 'Bengalí', 'Angora'],
    'Equino': ['Cuarto de Milla', 'Pura Sangre', 'Árabe', 'Criollo', 'Frisón'],
    'Bovino': ['Holstein', 'Brahman', 'Angus', 'Jersey', 'Normando'],
  };

  @override
  Widget build(BuildContext context) {
    final filtered = _clients.where((c) {
      if (_selectedZone != 'Todas' && c.zone != _selectedZone) return false;
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.document.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes y Zonas'),
        actions: [
          IconButton(
            tooltip: 'Exportar CSV / Excel',
            onPressed: () {
              final rows = _clients.map((c) => '${c.name},${c.document},${c.phone},${c.zone}').join('\n');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('CSV listo (${_clients.length} clientes):\n$rows')),
              );
            },
            icon: const Icon(Icons.table_view_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                ..._zones.map((z) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(z),
                      selected: _selectedZone == z,
                      onSelected: (_) => setState(() => _selectedZone = z),
                    ),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('Zona'),
                  onPressed: _showAddZoneDialog,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Busca por nombre, documento o teléfono...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final c = filtered[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          leading: CircleAvatar(child: Text(c.name[0])),
                          title: Text(c.name),
                          subtitle: Text('${c.document} · ${c.phone}'),
                          trailing: TextButton.icon(
                            onPressed: () => _showAddPetDialog(c),
                            icon: const Icon(Icons.pets, size: 18),
                            label: const Text('+ Mascota'),
                          ),
                          onTap: () => context.push(
                            AppRoutes.clientDetail,
                            extra: {
                              'id': c.id,
                              'name': c.name,
                              'document': c.document,
                              'phone': c.phone,
                              'email': c.email,
                              'address': c.address,
                              'zone': c.zone,
                              'patients': c.patientRecords,
                            },
                          ),
                        ),
                        if (c.patientRecords.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: c.patientRecords.map((p) {
                                final petName = (p['nombre'] as String?) ?? 'Mascota';
                                final species = (p['especie'] as String?) ?? '';
                                return ActionChip(
                                  avatar: const Icon(Icons.pets, size: 16),
                                  label: Text('$petName ($species)'),
                                  onPressed: () => context.push(
                                    AppRoutes.patientDetail,
                                    extra: {...p, 'tutor_name': c.name},
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddClientDialog,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo cliente'),
      ),
    );
  }

  Future<void> _showAddZoneDialog() async {
    final zoneCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva zona / grupo'),
        content: TextField(
          controller: zoneCtrl,
          decoration: const InputDecoration(labelText: 'Ej. Hacienda San José'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final z = zoneCtrl.text.trim();
              if (z.isNotEmpty && !_zones.contains(z)) {
                setState(() {
                  _zones.add(z);
                  _selectedZone = z;
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddClientDialog() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final docCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final petNameCtrl = TextEditingController();
    final breedCtrl = TextEditingController();
    String petSpecies = 'Canino';
    String selectedZone = _zones.length > 1 ? _zones[1] : 'Zona Norte';
    String? docError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Nuevo cliente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre del dueño *')),
                TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Correo electrónico')),
                TextField(
                  controller: docCtrl,
                  decoration: InputDecoration(labelText: 'Documento / Código postal', errorText: docError),
                ),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
                TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Dirección')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedZone,
                  decoration: const InputDecoration(labelText: 'Zona / Grupo'),
                  items: _zones.where((z) => z != 'Todas').map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(),
                  onChanged: (v) => setModalState(() => selectedZone = v ?? selectedZone),
                ),
                const Divider(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Primera mascota (opcional)', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                TextField(controller: petNameCtrl, decoration: const InputDecoration(labelText: 'Nombre de la mascota')),
                DropdownButtonFormField<String>(
                  initialValue: petSpecies,
                  decoration: const InputDecoration(labelText: 'Especie'),
                  items: _breedsBySpecies.keys.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setModalState(() => petSpecies = v ?? 'Canino'),
                ),
                TextField(controller: breedCtrl, decoration: const InputDecoration(labelText: 'Raza')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final doc = docCtrl.text.trim();
                if (doc.isNotEmpty && !RegExp(r'^[0-9kK.-]+$').hasMatch(doc)) {
                  setModalState(() => docError = 'Solo números, K, punto o guion');
                  return;
                }
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final phone = phoneCtrl.text.trim();
                final email = emailCtrl.text.trim();
                final address = addressCtrl.text.trim();
                final petName = petNameCtrl.text.trim();
                final entry = _ClientEntry(
                  id: 'local-${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  document: doc,
                  phone: phone,
                  email: email,
                  address: address,
                  zone: selectedZone,
                  patientRecords: petName.isNotEmpty
                      ? [
                          {
                            'nombre': petName,
                            'especie': petSpecies,
                            'raza': breedCtrl.text.trim(),
                            'peso_actual': '-',
                          },
                        ]
                      : [],
                );
                setState(() => _clients.insert(0, entry));
                Navigator.pop(ctx);
                try {
                  final remoteId = await _api.createTutor(
                    fullName: name,
                    email: email.isEmpty ? null : email,
                    phone: phone,
                    address: address.isEmpty ? null : address,
                    postalCode: doc,
                  );
                  if (remoteId != null && remoteId.isNotEmpty) {
                    entry.id = remoteId;
                  }
                  if (petName.isNotEmpty) {
                    await _api.createPatient(
                      tutorId: entry.id,
                      name: petName,
                      species: petSpecies,
                      breed: breedCtrl.text.trim(),
                    );
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cliente guardado en MySQL')),
                  );
                } catch (_) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Guardado local (sin conexión)')),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddPetDialog(_ClientEntry client) async {
    String species = 'Canino';
    String sex = 'Macho';
    final petCtrl = TextEditingController();
    final weightCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedBreed = '';

    Future<void> savePet(BuildContext ctx, {required bool goToConsultation}) async {
      final petName = petCtrl.text.trim();
      if (petName.isEmpty) return;
      final weight = double.tryParse(weightCtrl.text.trim().replaceAll(',', '.'));
      final notes = notesCtrl.text.trim();
      final record = <String, dynamic>{
        'tutor_id': client.id,
        'tutor_name': client.name,
        'nombre': petName,
        'especie': species,
        'raza': selectedBreed,
        'sexo': sex,
        'peso_actual': weight?.toString() ?? '-',
        'caracteristicas': notes,
      };
      setState(() => client.patientRecords.insert(0, record));
      Navigator.pop(ctx);

      try {
        final remoteId = await _api.createPatient(
          tutorId: client.id,
          name: petName,
          species: species,
          breed: selectedBreed,
          sex: sex,
          weight: weight,
          notes: notes.isEmpty ? null : notes,
        );
        if (remoteId != null) record['id'] = remoteId;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Paciente guardado en MySQL')),
          );
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Paciente guardado local (sin conexión)')),
          );
        }
      }

      if (!mounted) return;
      if (goToConsultation) {
        context.push(AppRoutes.consultation);
      } else {
        context.push(AppRoutes.patientDetail, extra: record);
      }
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('Paciente de ${client.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: petCtrl, decoration: const InputDecoration(labelText: 'Nombre de la mascota *')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: species,
                  decoration: const InputDecoration(labelText: 'Especie'),
                  items: _breedsBySpecies.keys
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setModalState(() => species = v ?? 'Canino'),
                ),
                const SizedBox(height: 8),
                Autocomplete<String>(
                  optionsBuilder: (textEditingValue) {
                    final list = _breedsBySpecies[species] ?? const [];
                    if (textEditingValue.text.isEmpty) return list;
                    return list.where(
                      (b) => b.toLowerCase().contains(textEditingValue.text.toLowerCase()),
                    );
                  },
                  onSelected: (val) => selectedBreed = val,
                  fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(labelText: 'Raza (autocompletado)'),
                    onChanged: (v) => selectedBreed = v,
                  ),
                ),
                const SizedBox(height: 8),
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
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Peso (kg)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Alergias / características'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => savePet(ctx, goToConsultation: false),
              child: const Text('Guardar y ver ficha'),
            ),
            FilledButton(
              onPressed: () => savePet(ctx, goToConsultation: true),
              child: const Text('Guardar e ir a consulta'),
            ),
          ],
        ),
      ),
    );
  }
}
