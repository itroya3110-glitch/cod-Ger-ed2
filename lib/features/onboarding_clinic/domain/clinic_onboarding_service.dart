import '../../auth/domain/auth_user.dart';

/// Resultado de validación de creación o unión a una clínica.
class OnboardingValidationResult {
  const OnboardingValidationResult.ok()
      : isValid = true,
        errorMessage = null;

  const OnboardingValidationResult.error(this.errorMessage) : isValid = false;

  final bool isValid;
  final String? errorMessage;
}

/// Reglas de dominio para el onboarding multi-clínica (crear, código o solicitud).
class ClinicOnboardingService {
  const ClinicOnboardingService();

  /// Valida los campos obligatorios para crear una clínica (prueba de 7 días).
  OnboardingValidationResult validateCreateClinic({
    required String commercialName,
    required String nit,
    required String phone,
  }) {
    if (commercialName.trim().isEmpty) {
      return const OnboardingValidationResult.error(
        'El nombre comercial es obligatorio.',
      );
    }
    if (nit.trim().isEmpty) {
      return const OnboardingValidationResult.error(
        'El NIT / Tax ID es obligatorio.',
      );
    }
    if (phone.trim().isEmpty) {
      return const OnboardingValidationResult.error(
        'El teléfono de la clínica es obligatorio.',
      );
    }
    return const OnboardingValidationResult.ok();
  }

  /// Valida un código de invitación de 6 caracteres y la licencia si es veterinario.
  OnboardingValidationResult validateJoinWithCode({
    required String code,
    required UserRole assignedRole,
    String? professionalLicense,
    required DateTime expiresAt,
    required int remainingUses,
    DateTime? now,
  }) {
    final normalized = code.trim();
    if (normalized.length != 6) {
      return const OnboardingValidationResult.error(
        'El código de invitación debe tener exactamente 6 caracteres.',
      );
    }
    final current = now ?? DateTime.now();
    if (current.isAfter(expiresAt)) {
      return const OnboardingValidationResult.error(
        'El código de invitación ha caducado.',
      );
    }
    if (remainingUses <= 0) {
      return const OnboardingValidationResult.error(
        'El código de invitación alcanzó el límite de usos.',
      );
    }
    if (assignedRole == UserRole.veterinarian &&
        (professionalLicense == null || professionalLicense.trim().isEmpty)) {
      return const OnboardingValidationResult.error(
        'La licencia profesional es obligatoria para el rol de veterinario.',
      );
    }
    return const OnboardingValidationResult.ok();
  }
}
