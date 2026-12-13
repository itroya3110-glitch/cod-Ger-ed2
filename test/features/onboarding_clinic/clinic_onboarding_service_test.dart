import 'package:flutter_test/flutter_test.dart';
import 'package:vetet/features/auth/domain/auth_user.dart';
import 'package:vetet/features/onboarding_clinic/domain/clinic_onboarding_service.dart';

void main() {
  const service = ClinicOnboardingService();

  group('ClinicOnboardingService', () {
    test('valida creación de clínica con campos obligatorios', () {
      expect(
        service
            .validateCreateClinic(
              commercialName: 'Clínica Central',
              nit: '900111222-3',
              phone: '+576045550101',
            )
            .isValid,
        isTrue,
      );

      expect(
        service
            .validateCreateClinic(
              commercialName: '',
              nit: '900111222-3',
              phone: '+576045550101',
            )
            .isValid,
        isFalse,
      );
    });

    test('valida código de 6 caracteres, vigencia, usos y licencia veterinaria', () {
      final future = DateTime(2026, 12, 20);
      final now = DateTime(2026, 12, 13);

      expect(
        service
            .validateJoinWithCode(
              code: 'VET123',
              assignedRole: UserRole.veterinarian,
              professionalLicense: 'TP 12345',
              expiresAt: future,
              remainingUses: 3,
              now: now,
            )
            .isValid,
        isTrue,
      );

      expect(
        service
            .validateJoinWithCode(
              code: 'VET123',
              assignedRole: UserRole.veterinarian,
              professionalLicense: '',
              expiresAt: future,
              remainingUses: 3,
              now: now,
            )
            .isValid,
        isFalse,
      );

      expect(
        service
            .validateJoinWithCode(
              code: 'SHORT',
              assignedRole: UserRole.reception,
              expiresAt: future,
              remainingUses: 1,
              now: now,
            )
            .isValid,
        isFalse,
      );
    });
  });

  group('AuthUser', () {
    test('solo veterinario con licencia puede firmar informes clínicos', () {
      const vet = AuthUser(
        id: '1',
        email: 'vet@clinica.com',
        fullName: 'Dra. Laura',
        clinicId: 'c1',
        role: UserRole.veterinarian,
        professionalLicense: 'TP 12345',
      );
      const reception = AuthUser(
        id: '2',
        email: 'rec@clinica.com',
        fullName: 'Carlos',
        clinicId: 'c1',
        role: UserRole.reception,
      );

      expect(vet.canSignClinicalReports, isTrue);
      expect(reception.canSignClinicalReports, isFalse);
    });
  });
}
