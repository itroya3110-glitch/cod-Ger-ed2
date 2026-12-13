/// Roles soportados en VetET según el modelo multi-clínica.
enum UserRole {
  superAdmin,
  clinicAdmin,
  veterinarian,
  reception,
  assistant,
}

/// Usuario autenticado en VetET.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.clinicId,
    this.role,
    this.professionalLicense,
  });

  final String id;
  final String email;
  final String fullName;
  final String? clinicId;
  final UserRole? role;
  final String? professionalLicense;

  bool get hasClinic => clinicId != null && clinicId!.isNotEmpty;

  /// Solo un veterinario con licencia profesional puede firmar informes.
  bool get canSignClinicalReports =>
      role == UserRole.veterinarian &&
      professionalLicense != null &&
      professionalLicense!.trim().isNotEmpty;
}
