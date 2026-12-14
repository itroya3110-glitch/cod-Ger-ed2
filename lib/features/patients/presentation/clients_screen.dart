import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/network/vetet_api_client.dart';

class _ClientEntry {
  _ClientEntry({
    required this.name,
    required this.document,
    required this.phone,
    this.zone = 'Zona Norte',
    List<String>? pets,
  }) : pets = pets ?? [];

  final String name;
  final String document;
  final String phone;
  final String zone;
  final List<String> pets;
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
  static const _zones = ['Todas', 'Zona Norte', 'Centro Ecuestre', 'Hacienda El Roble'];

  @override
  void initState() {
    super.initState();
    _loadRemoteTutors();
  }

  Future<void> _loadRemoteTutors() async {
    try {
      final items = await _api.fetchTutors();
      if (!mounted || items.isEmpty) return;
      setState(() {
        _clients
          ..clear()
          ..addAll(
            items.map(
              (m) => _ClientEntry(
                name: (m['nombre_completo'] as String?) ?? 'Sin nombre',
                document: (m['codigo_postal'] as String?) ?? '-',
                phone: (m['telefono'] as String?) ?? '-',
              ),
            ),
          );
      });
    } catch (_) {
      // Mantiene datos locales si no hay conexión
    }
  }

  final List<_ClientEntry> _clients = [
    _ClientEntry(name: 'Elena Soto', document: '1500705478', phone: '+56 9 6345 6789', zone: 'Zona Norte', pets: ['Luna (Felino)']),
    _ClientEntry(name: 'Diego Rojas', document: '98765432-1', phone: '+56 9 7234 5678', zone: 'Centro Ecuestre', pets: ['Toby (Canino)']),
    _ClientEntry(name: 'Camila Fuentes', document: '12345678-9', phone: '+56 9 8123 4567', zone: 'Hacienda El Roble', pets: ['Michi (Felino)']),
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
              children: _zones.map((z) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(z),
                    selected: _selectedZone == z,
                    onSelected: (_) => setState(() => _selectedZone = z),
                  ),
                );
              }).toList(),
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
                  child: ListTile(
                    leading: CircleAvatar(child: Text(c.name[0])),
                    title: Text(c.name),
                    subtitle: Text('${c.document} · ${c.phone}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAddPetDialog(c),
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

  Future<void> _showAddClientDialog() async {
    final nameCtrl = TextEditingController();
    final docCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String? docError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Nuevo cliente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre del dueño *')),
              TextField(
                controller: docCtrl,
                decoration: InputDecoration(labelText: 'Documento', errorText: docError),
              ),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
            ],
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
                setState(() {
                  _clients.insert(
                    0,
                    _ClientEntry(
                      name: name,
                      document: doc,
                      phone: phone,
                    ),
                  );
                });
                Navigator.pop(ctx);
                try {
                  await _api.createTutor(
                    fullName: name,
                    phone: phone,
                    postalCode: doc,
                  );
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
    final petCtrl = TextEditingController();
    String selectedBreed = '';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('Paciente de ${client.name}'),
          content: Column(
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
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push(AppRoutes.patientDetail);
              },
              child: const Text('Ver ficha'),
            ),
            FilledButton(
              onPressed: () {
                if (petCtrl.text.trim().isEmpty) return;
                setState(() => client.pets.add('${petCtrl.text.trim()} ($species · $selectedBreed)'));
                Navigator.pop(ctx);
                context.push(AppRoutes.consultation);
              },
              child: const Text('Guardar e ir a consulta'),
            ),
          ],
        ),
      ),
    );
  }
}
