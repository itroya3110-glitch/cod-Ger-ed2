import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/network/vetet_api_client.dart';

/// Historial de Consultas conectadas a MySQL (`api.php?action=consultas`).
class ConsultationsHistoryScreen extends StatefulWidget {
  const ConsultationsHistoryScreen({super.key});

  @override
  State<ConsultationsHistoryScreen> createState() =>
      _ConsultationsHistoryScreenState();
}

class _ConsultationsHistoryScreenState extends State<ConsultationsHistoryScreen> {
  final _api = VetEtApiClient();
  bool _loading = true;
  List<Map<String, dynamic>> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await _api.fetchConsultations();
      if (!mounted) return;
      setState(() {
        _items = res;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Consultas'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Aún no hay consultas registradas en MySQL.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (_, i) {
                    final c = _items[i];
                    final diag = (c['diagnostico_resumen_dueno'] as String?) ?? 'Sin diagnóstico';
                    final total = c['total_cargos']?.toString() ?? '0.00';
                    final status = (c['estado_pago'] as String?) ?? 'pendiente';
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.assignment_outlined),
                        title: Text(diag.isEmpty ? 'Consulta clínica' : diag),
                        subtitle: Text('Total: \$$total · Urgencia: ${c['urgencia_escala'] ?? '-'}/10'),
                        trailing: Chip(
                          label: Text(status),
                          backgroundColor: (status == 'pagado'
                                  ? AppTheme.syncedGreen
                                  : AppTheme.offlineAmber)
                              .withValues(alpha: 0.15),
                        ),
                        onTap: () => context.push(AppRoutes.reportPreview),
                      ),
                    );
                  },
                ),
    );
  }
}
