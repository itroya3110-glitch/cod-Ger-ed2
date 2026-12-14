import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';

/// Recorrido inicial de 4 pantallas explicando qué hace VetET.
class OnboardingTourScreen extends StatefulWidget {
  const OnboardingTourScreen({super.key});

  @override
  State<OnboardingTourScreen> createState() => _OnboardingTourScreenState();
}

class _OnboardingTourScreenState extends State<OnboardingTourScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      Icons.pets_rounded,
      'Historial clínico multiespecie',
      'Registra tutores por zonas, signos vitales con selectores rápidos y notas con dictado por voz.',
    ),
    (
      Icons.cloud_off_outlined,
      '100% operativo sin señal',
      'Trabaja en campo o haciendas sin internet; tus consultas se guardan y sincronizan al volver la red.',
    ),
    (
      Icons.draw_outlined,
      'Diagramas anatómicos y Odontograma',
      'Dibuja lesiones sobre siluetas por especialidad, marca piezas dentales y adjunta fotos clínicas.',
    ),
    (
      Icons.picture_as_pdf_outlined,
      'Informes PDF y Ticket 58 mm',
      'Genera reportes claros con tu logotipo, envíalos por WhatsApp o imprime en impresora térmica.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Saltar'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) {
                final s = _slides[i];
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(s.$1, size: 52, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        s.$2,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s.$3,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_slides.length, (i) {
              final active = i == _page;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? theme.colorScheme.primary : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton(
              onPressed: () {
                if (_page < _slides.length - 1) {
                  _controller.nextPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                } else {
                  context.go(AppRoutes.login);
                }
              },
              child: Text(_page < _slides.length - 1 ? 'Siguiente' : 'Empezar'),
            ),
          ),
        ],
      ),
    );
  }
}
