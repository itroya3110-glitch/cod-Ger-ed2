import 'package:material_ui/material_ui.dart';

/// Módulo T08: Agenda de citas veterinarias.
class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agenda de Citas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.event_available_outlined),
              title: Text('Luna (Felino) · Control vacunas'),
              subtitle: Text('Hoy 15:30 · Dr. Vicente Herrera'),
            ),
          ),
        ],
      ),
    );
  }
}
