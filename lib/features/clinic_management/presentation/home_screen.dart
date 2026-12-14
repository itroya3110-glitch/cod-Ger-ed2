import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';

/// Home de la clínica veterinaria con especialidades activas y estado de red.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final specialties = [
      ('Medicina general', Icons.medical_services_outlined, true),
      ('Ginecología', Icons.favorite_border, true),
      ('Cardiología', Icons.monitor_heart_outlined, false),
      ('Dermatología', Icons.healing_outlined, false),
      ('Odontología', Icons.health_and_safety_outlined, false),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('VetET — Clínica Central'),
        actions: [
          IconButton(
            tooltip: 'Insumos y Balance',
            onPressed: () => context.push(AppRoutes.suppliesBalance),
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.syncedGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_done_outlined, size: 16, color: AppTheme.syncedGreen),
                SizedBox(width: 4),
                Text('Online', style: TextStyle(fontSize: 12, color: AppTheme.syncedGreen)),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Especialidades',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...specialties.map(
            (item) => Card(
              child: ListTile(
                leading: Icon(item.$2),
                title: Text(item.$1),
                subtitle: Text(item.$3 ? 'Módulo activo' : 'Disponible para activar'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  if (item.$1 == 'Odontología') {
                    context.push(AppRoutes.odontogram);
                  } else if (item.$1 == 'Ginecología') {
                    context.push(AppRoutes.gynecology);
                  } else {
                    context.push(AppRoutes.clients);
                  }
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.consultation),
        icon: const Icon(Icons.add),
        label: const Text('Nueva consulta'),
      ),
    );
  }
}
