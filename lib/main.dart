import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/config/app_config.dart';
import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/network/supabase_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSupabaseIfConfigured(AppConfig.dev);
  runApp(const ProviderScope(child: VetEtApp()));
}

class VetEtApp extends StatelessWidget {
  const VetEtApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter();
    return MaterialApp.router(
      title: 'VetET',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
