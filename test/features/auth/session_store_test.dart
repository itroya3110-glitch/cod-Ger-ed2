import 'package:flutter_test/flutter_test.dart';
import 'package:vetet/features/auth/data/session_store.dart';
import 'package:vetet/features/auth/domain/auth_user.dart';

void main() {
  test('SessionStore.parseRole maps known roles and defaults safely', () {
    expect(SessionStore.parseRole('superAdmin'), UserRole.superAdmin);
    expect(SessionStore.parseRole('clinicAdmin'), UserRole.clinicAdmin);
    expect(SessionStore.parseRole('veterinarian'), UserRole.veterinarian);
    expect(SessionStore.parseRole('reception'), UserRole.reception);
    expect(SessionStore.parseRole('assistant'), UserRole.assistant);
    expect(SessionStore.parseRole('unknown'), UserRole.veterinarian);
  });

  test('SessionStore.roleLabel returns Spanish labels', () {
    expect(SessionStore.roleLabel(UserRole.superAdmin), 'Super Admin');
    expect(SessionStore.roleLabel(UserRole.clinicAdmin), 'Admin Clínica');
    expect(SessionStore.roleLabel(null), 'Invitado');
  });

  test('SessionStore.fromApiMap builds AuthUser', () {
    final user = SessionStore.fromApiMap({
      'id': 'u-1',
      'correo': 'admin@vetet.app',
      'nombre_completo': 'Administrador VetET',
      'clinica_id': 'c-1',
      'rol': 'superAdmin',
    });
    expect(user.id, 'u-1');
    expect(user.email, 'admin@vetet.app');
    expect(user.role, UserRole.superAdmin);
    expect(user.hasClinic, isTrue);
  });
}
