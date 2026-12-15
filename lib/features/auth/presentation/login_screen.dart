import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/app_router.dart';
import '../../../core/network/vetet_api_client.dart';
import '../data/session_store.dart';
import '../domain/auth_user.dart';

/// Pantalla de inicio de sesión y acceso a onboarding multi-clínica.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _api = VetEtApiClient();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa tu correo y contraseña')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final userMap = await _api.login(email: email, password: pass);
      if (userMap.isEmpty) {
        throw Exception('Respuesta inválida del servidor');
      }
      await SessionStore.save(SessionStore.fromApiMap(userMap));
      if (!mounted) return;
      context.go(AppRoutes.home);
    } on DioException catch (e) {
      if (!mounted) return;
      final serverMsg = (e.response?.data is Map)
          ? (e.response?.data['error'] as String?)
          : null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            serverMsg ?? 'No se pudo conectar con el servidor. Usa "Modo demo offline" si estás sin red.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al iniciar sesión')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _enterOfflineDemo() async {
    await SessionStore.save(
      const AuthUser(
        id: 'offline-demo',
        email: 'demo@vetet.local',
        fullName: 'Modo Demo Offline',
        clinicId: '00000000-0000-0000-0000-000000000001',
        role: UserRole.clinicAdmin,
      ),
    );
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  Future<void> _showRegisterDialog() async {
    final nameCtrl = TextEditingController();
    final clinicCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedRole = 'clinicAdmin';
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Crear clínica / cuenta (7 días)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre completo *'),
                ),
                TextField(
                  controller: clinicCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre de la clínica'),
                ),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo electrónico *'),
                ),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña (mín. 6) *'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items: const [
                    DropdownMenuItem(value: 'clinicAdmin', child: Text('Admin Clínica')),
                    DropdownMenuItem(value: 'veterinarian', child: Text('Veterinario')),
                    DropdownMenuItem(value: 'reception', child: Text('Recepción')),
                    DropdownMenuItem(value: 'assistant', child: Text('Auxiliar')),
                  ],
                  onChanged: (v) => setModalState(() => selectedRole = v ?? 'clinicAdmin'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final email = emailCtrl.text.trim();
                      final pass = passCtrl.text;
                      if (name.isEmpty || email.isEmpty || pass.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Completa nombre, correo y contraseña (mínimo 6 caracteres)'),
                          ),
                        );
                        return;
                      }
                      setModalState(() => submitting = true);
                      try {
                        final userMap = await _api.register(
                          fullName: name,
                          email: email,
                          password: pass,
                          role: selectedRole,
                          clinicName: clinicCtrl.text.trim(),
                        );
                        await SessionStore.save(SessionStore.fromApiMap(userMap));
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        context.go(AppRoutes.home);
                      } on DioException catch (e) {
                        setModalState(() => submitting = false);
                        if (!mounted) return;
                        final msg = (e.response?.data is Map)
                            ? (e.response?.data['error'] as String?)
                            : null;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg ?? 'No se pudo registrar la cuenta')),
                        );
                      }
                    },
              child: Text(submitting ? 'Creando...' : 'Crear cuenta'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/equutech_logo.png',
                      height: 84,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'VetET',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gestión veterinaria offline-first',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscurePass,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loading ? null : _handleLogin,
                    child: Text(_loading ? 'Validando...' : 'Entrar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _enterOfflineDemo,
                    icon: const Icon(Icons.offline_bolt_outlined),
                    label: const Text('Modo demo offline'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse('https://veterinaria.ilionsystems.com/descargar.html'),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.android),
                    label: const Text('Descargar instalador APK (Android)'),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => context.push(AppRoutes.tour),
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Ver recorrido inicial (4 pantallas)'),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    '¿Primera vez en VetET?',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Crear clínica (7 días)'),
                        onPressed: _showRegisterDialog,
                      ),
                      ActionChip(
                        label: const Text('Tengo un código'),
                        onPressed: _showRegisterDialog,
                      ),
                      ActionChip(
                        label: const Text('Solicitar acceso'),
                        onPressed: _showRegisterDialog,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
