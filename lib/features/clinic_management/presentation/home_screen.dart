import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../auth/data/session_store.dart';
import '../../auth/domain/auth_user.dart';

/// Home de la clínica veterinaria (responsivo móvil y tablet estilo Stitch v2).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final specialties = [
      ('Medicina general', Icons.medical_services_outlined, true, 'Gratuita · Vacunas y consulta'),
      ('Odontología', Icons.health_and_safety_outlined, true, 'Módulo activo · Odontograma'),
      ('Ginecología', Icons.favorite_border, true, 'Módulo activo · Reproducción'),
      ('Cardiología', Icons.monitor_heart_outlined, false, 'Desbloquear suscripción'),
      ('Dermatología', Icons.healing_outlined, false, 'Desbloquear suscripción'),
    ];

    return ValueListenableBuilder<AuthUser?>(
      valueListenable: SessionStore.currentUser,
      builder: (context, user, _) {
        final isAdmin = user?.role == UserRole.superAdmin || user?.role == UserRole.clinicAdmin;
        return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VetET — Clínica Central'),
            if (user != null)
              Text(
                '${user.fullName} · ${SessionStore.roleLabel(user.role)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Panel SaaS',
              onPressed: () => context.push(AppRoutes.saasAdmin),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          IconButton(
            tooltip: 'Agenda',
            onPressed: () => context.push(AppRoutes.agenda),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Historial de Consultas',
            onPressed: () => context.push(AppRoutes.consultationsHistory),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Insumos y Balance',
            onPressed: () => context.push(AppRoutes.suppliesBalance),
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          IconButton(
            tooltip: 'Ayuda',
            onPressed: () => context.push(AppRoutes.help),
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await SessionStore.clear();
              if (!context.mounted) return;
              context.go(AppRoutes.login);
            },
            icon: const Icon(Icons.logout),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final crossAxisCount = constraints.maxWidth >= 1000 ? 3 : (isWide ? 2 : 1);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Módulos y Especialidades',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 86,
                ),
                itemCount: specialties.length,
                itemBuilder: (_, idx) {
                  final item = specialties[idx];
                  final active = item.$3;
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (item.$1 == 'Odontología') {
                          context.push(AppRoutes.odontogram);
                        } else if (item.$1 == 'Ginecología') {
                          context.push(AppRoutes.gynecology);
                        } else {
                          context.push(AppRoutes.clients);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: (active
                                      ? AppTheme.primaryEmerald
                                      : Colors.grey)
                                  .withValues(alpha: 0.12),
                              child: Icon(
                                item.$2,
                                color: active ? AppTheme.primaryEmerald : Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(
                                    item.$4,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(active ? Icons.chevron_right : Icons.lock_outline),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.consultation),
        icon: const Icon(Icons.add),
        label: const Text('Nueva consulta'),
      ),
        );
      },
    );
  }
}
