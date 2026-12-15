import 'package:flutter/foundation.dart';

import '../domain/auth_user.dart';

/// Almacén reactivo de la sesión autenticada de VetET.
class SessionStore {
  SessionStore._();

  static final ValueNotifier<AuthUser?> currentUser = ValueNotifier<AuthUser?>(null);

  static UserRole parseRole(String? raw) {
    switch (raw?.trim()) {
      case 'superAdmin':
        return UserRole.superAdmin;
      case 'clinicAdmin':
        return UserRole.clinicAdmin;
      case 'veterinarian':
        return UserRole.veterinarian;
      case 'reception':
        return UserRole.reception;
      case 'assistant':
        return UserRole.assistant;
      default:
        return UserRole.veterinarian;
    }
  }

  static String roleLabel(UserRole? role) {
    switch (role) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.clinicAdmin:
        return 'Admin Clínica';
      case UserRole.veterinarian:
        return 'Veterinario';
      case UserRole.reception:
        return 'Recepción';
      case UserRole.assistant:
        return 'Auxiliar';
      case null:
        return 'Invitado';
    }
  }

  static AuthUser fromApiMap(Map<String, dynamic> m) {
    return AuthUser(
      id: (m['id'] as String?) ?? '',
      email: (m['correo'] as String?) ?? '',
      fullName: (m['nombre_completo'] as String?) ?? 'Usuario VetET',
      clinicId: m['clinica_id'] as String?,
      role: parseRole(m['rol'] as String?),
      professionalLicense: m['licencia_profesional'] as String?,
    );
  }

  static Future<void> save(AuthUser user) async {
    currentUser.value = user;
  }

  static Future<void> load() async {}

  static Future<void> clear() async {
    currentUser.value = null;
  }
}
