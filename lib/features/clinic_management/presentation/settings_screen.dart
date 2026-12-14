import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/user_preferences.dart';

/// Pantalla de Ajustes Globales: Idioma (ES/EN), Unidad de peso (kg/lb) y Moneda.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider);
    final notifier = ref.read(userPreferencesProvider.notifier);
    final isEn = prefs.languageCode == 'en';

    return Scaffold(
      appBar: AppBar(title: Text(isEn ? 'Settings' : 'Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(isEn ? 'Language' : 'Idioma'),
              trailing: DropdownButton<String>(
                value: prefs.languageCode,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'es', child: Text('Español')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (v) {
                  if (v != null) notifier.setLanguage(v);
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.monitor_weight_outlined),
              title: Text(isEn ? 'Weight unit' : 'Unidad de peso'),
              trailing: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'kg', label: Text('kg')),
                  ButtonSegment(value: 'lb', label: Text('lb')),
                ],
                selected: {prefs.weightUnit},
                onSelectionChanged: (s) => notifier.setWeightUnit(s.first),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(isEn ? 'Currency' : 'Moneda'),
              trailing: DropdownButton<String>(
                value: prefs.currency,
                underline: const SizedBox.shrink(),
                items: const ['USD', 'CLP', 'COP', 'MXN', 'EUR']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) notifier.setCurrency(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
