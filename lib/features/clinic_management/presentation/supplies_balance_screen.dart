import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

class _SupplyItem {
  _SupplyItem({
    required this.name,
    required this.unitCost,
    required this.stock,
    this.unit = 'unidad',
  });

  final String name;
  final double unitCost;
  final double stock;
  final String unit;
}

class _PaymentRecord {
  _PaymentRecord({
    required this.concept,
    required this.amount,
    required this.method,
    required this.isPaid,
  });

  final String concept;
  final double amount;
  final String method;
  bool isPaid;
}

/// Módulo Fase B: Catálogo personalizable de insumos y Balance financiero.
class SuppliesBalanceScreen extends StatefulWidget {
  const SuppliesBalanceScreen({super.key});

  @override
  State<SuppliesBalanceScreen> createState() => _SuppliesBalanceScreenState();
}

class _SuppliesBalanceScreenState extends State<SuppliesBalanceScreen> {
  final List<_SupplyItem> _supplies = [
    _SupplyItem(name: 'Sedación equina', unitCost: 12.0, stock: 10, unit: 'dosis'),
    _SupplyItem(name: 'Jeringas 10 ml', unitCost: 0.5, stock: 50, unit: 'unidad'),
    _SupplyItem(name: 'Gasas estériles', unitCost: 1.2, stock: 30, unit: 'paquete'),
  ];

  final List<_PaymentRecord> _records = [
    _PaymentRecord(concept: 'Consulta #0001 · Luna', amount: 45.0, method: 'Transferencia', isPaid: true),
    _PaymentRecord(concept: 'Consulta #0002 · Tornado', amount: 80.0, method: 'Efectivo', isPaid: false),
  ];

  double get _totalIncome =>
      _records.where((r) => r.isPaid).fold<double>(0, (s, r) => s + r.amount);

  double get _totalPending =>
      _records.where((r) => !r.isPaid).fold<double>(0, (s, r) => s + r.amount);

  double get _inventoryValue =>
      _supplies.fold<double>(0, (s, i) => s + (i.unitCost * i.stock));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Insumos y Balance'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Insumos'),
              Tab(text: 'Balance'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._supplies.asMap().entries.map((e) {
                  final i = e.key;
                  final s = e.value;
                  return Card(
                    child: ListTile(
                      title: Text(s.name),
                      subtitle: Text(
                        'Costo: \$${s.unitCost.toStringAsFixed(2)} · Stock: ${s.stock} ${s.unit}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _supplies.removeAt(i)),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _addSupplyDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar insumo'),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: AppTheme.primaryEmerald.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ingresos cobrados: \$${_totalIncome.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Por cobrar (Pendiente): \$${_totalPending.toStringAsFixed(2)}'),
                        Text('Valor en insumos: \$${_inventoryValue.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ..._records.map((r) {
                  return Card(
                    child: ListTile(
                      title: Text(r.concept),
                      subtitle: Text('${r.method} · \$${r.amount.toStringAsFixed(2)}'),
                      trailing: ActionChip(
                        label: Text(r.isPaid ? 'Pagado' : 'Pendiente'),
                        backgroundColor: (r.isPaid ? AppTheme.syncedGreen : AppTheme.offlineAmber)
                            .withValues(alpha: 0.15),
                        onPressed: () => setState(() => r.isPaid = !r.isPaid),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSupplyDialog() async {
    final nameCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '0.00');
    final stockCtrl = TextEditingController(text: '1');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo insumo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre *')),
            TextField(
              controller: costCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Costo unitario'),
            ),
            TextField(
              controller: stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock inicial'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                _supplies.add(
                  _SupplyItem(
                    name: nameCtrl.text.trim(),
                    unitCost: double.tryParse(costCtrl.text) ?? 0.0,
                    stock: double.tryParse(stockCtrl.text) ?? 1.0,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
