/// Entornos soportados por VetET.
enum AppFlavor { dev, staging, prod }

/// Configuración centralizada de entorno y feature flags para evolución modular.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    this.enableAiAssistant = true,
    this.enableThermalPrinting = true,
    this.enableAutoUpdate = true,
  });

  final AppFlavor flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final bool enableAiAssistant;
  final bool enableThermalPrinting;
  final bool enableAutoUpdate;

  static const AppConfig dev = AppConfig(
    flavor: AppFlavor.dev,
    supabaseUrl: String.fromEnvironment('SUPABASE_URL', defaultValue: ''),
    supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: ''),
  );
}
