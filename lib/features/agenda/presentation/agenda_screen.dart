import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

class _AppointmentItem {
  _AppointmentItem({
    required this.time,
    required this.patient,
    required this.doctor,
    required this.status,
  });

  final String time;
  final String patient;
  final String doctor;
  String status;
}

/// Agenda semanal por médico, franjas de 30 min y estados (inspirado en ClinicaVet).
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  String _selectedDoctor = 'Todos';
  static const _doctors = ['Todos', 'Dr. Vicente Herrera', 'Dra. Laura Gómez'];
  static const _statuses = ['Pendiente', 'Confirmada', 'Atendida', 'Cancelada'];

  final List<_AppointmentItem> _appointments = [
    _AppointmentItem(time: '09:00', patient: 'Luna (Felino) · Vacuna', doctor: 'Dr. Vicente Herrera', status: 'Confirmada'),
    _AppointmentItem(time: '10:30', patient: 'Tornado (Equino) · Odontología', doctor: 'Dra. Laura Gómez', status: 'Pendiente'),
    _AppointmentItem(time: '15:30', patient: 'Toby (Canino) · Control', doctor: 'Dr. Vicente Herrera', status: 'Atendida'),
  ];

  Color _statusColor(String s) {
    return switch (s) {
      'Confirmada' => AppTheme.primaryEmerald,
      'Atendida' => AppTheme.syncedGreen,
      'Cancelada' => AppTheme.alertRed,
      _ => AppTheme.offlineAmber,
    };
  }

  @override
  Widget build(BuildContext context) {
    final visible = _appointments
        .where((a) => _selectedDoctor == 'Todos' || a.doctor == _selectedDoctor)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Agenda de Citas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedDoctor,
              decoration: const InputDecoration(
                labelText: 'Filtrar por médico',
                border: OutlineInputBorder(),
              ),
              items: _doctors
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedDoctor = v ?? 'Todos'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: visible.length,
              itemBuilder: (_, i) {
                final a = visible[i];
                final c = _statusColor(a.status);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: c.withValues(alpha: 0.15),
                      child: Text(a.time, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(a.patient),
                    subtitle: Text(a.doctor),
                    trailing: DropdownButton<String>(
                      value: a.status,
                      underline: const SizedBox.shrink(),
                      items: _statuses
                          .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => a.status = v);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAppointmentDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nueva cita'),
      ),
    );
  }

  Future<void> _addAppointmentDialog() async {
    final patientCtrl = TextEditingController();
    String time = '11:00';
    String doctor = 'Dr. Vicente Herrera';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva cita (sin cobro)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: patientCtrl, decoration: const InputDecoration(labelText: 'Paciente y motivo *')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: time,
              decoration: const InputDecoration(labelText: 'Horario (30 min)'),
              items: const ['09:00', '09:30', '10:00', '10:30', '11:00', '11:30', '15:00', '16:00']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => time = v ?? '11:00',
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: doctor,
              decoration: const InputDecoration(labelText: 'Médico'),
              items: _doctors
                  .where((d) => d != 'Todos')
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => doctor = v ?? 'Dr. Vicente Herrera',
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (patientCtrl.text.trim().isEmpty) return;
              setState(() {
                _appointments.add(
                  _AppointmentItem(
                    time: time,
                    patient: patientCtrl.text.trim(),
                    doctor: doctor,
                    status: 'Pendiente',
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Agendar'),
          ),
        ],
      ),
    );
  }
}
