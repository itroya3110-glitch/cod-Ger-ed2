import 'package:material_ui/material_ui.dart';

/// Modal de auto-actualización APK con barra de progreso en % (estilo build 12 -> 14).
class UpdateDialog extends StatelessWidget {
  const UpdateDialog({
    super.key,
    required this.installedBuild,
    required this.newBuild,
    required this.versionName,
    required this.changelog,
    required this.progress,
    required this.isDownloading,
    required this.onUpdatePressed,
  });

  final int installedBuild;
  final int newBuild;
  final String versionName;
  final String changelog;
  final double progress;
  final bool isDownloading;
  final VoidCallback onUpdatePressed;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round().clamp(0, 100);
    return AlertDialog(
      title: const Text('Hay una versión nueva'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instalada: build $installedBuild · Nueva: build $newBuild',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text('Versión $versionName: $changelog'),
          if (isDownloading) ...[
            const SizedBox(height: 14),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 6),
            Text('Descargando... $pct %'),
          ],
        ],
      ),
      actions: [
        if (!isDownloading)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Después'),
          ),
        FilledButton(
          onPressed: isDownloading ? null : onUpdatePressed,
          child: Text(isDownloading ? 'Descargando...' : 'Actualizar ahora'),
        ),
      ],
    );
  }
}
