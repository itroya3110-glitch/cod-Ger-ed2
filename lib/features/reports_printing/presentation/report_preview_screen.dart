import 'package:material_ui/material_ui.dart';

/// Pantalla 5 (Stitch): Vista previa de Informe PDF y Ticket térmico 58 mm.
class ReportPreviewScreen extends StatelessWidget {
  const ReportPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe INF-20261213-0001')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Clínica Central · VetET',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Divider(),
                  const Text('Paciente: Luna (Felino · Siamés)'),
                  const Text('Tutor: Jhonny Gallego'),
                  const SizedBox(height: 8),
                  const Text('Diagnóstico: Presuntivo — Control general'),
                  const Text('Total cotización: \$18.000'),
                  const SizedBox(height: 12),
                  Container(
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Firma digital del Veterinario (TP 12345)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Descargar PDF'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined),
            label: const Text('Compartir por WhatsApp'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Ver / Imprimir ticket 58 mm'),
          ),
        ],
      ),
    );
  }
}
