import 'package:material_ui/material_ui.dart';

/// Módulo T08: Panel SaaS (Super Admin) para gestión multi-clínica.
class SaasAdminScreen extends StatelessWidget {
  const SaasAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel SaaS — VetET')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.apartment_outlined),
              title: Text('Clínicas activas: 4 · Usuarios: 10'),
              subtitle: Text('Solicitudes pendientes por aprobar'),
            ),
          ),
        ],
      ),
    );
  }
}
