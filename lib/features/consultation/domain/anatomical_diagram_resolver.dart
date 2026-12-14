/// Especialidades clínicas que determinan la capa anatómica del lienzo.
enum ClinicalSpecialty {
  generalMedicine,
  dermatology,
  cardiology,
  dentistry,
  orthopedics,
}

/// Etapa de edad para adaptar proporciones y dentición.
enum AgeStage { puppyOrYoung, adult, senior }

/// Vistas estándar del diagrama anatómico.
enum DiagramView { leftLateral, rightLateral, frontal, superior }

/// Resultado de resolución de silueta anatómica (asset local, caché o IA).
class DiagramAssetResolution {
  const DiagramAssetResolution({
    required this.cacheKey,
    required this.localAssetPath,
    required this.aiGenerationPrompt,
  });

  final String cacheKey;
  final String? localAssetPath;
  final String aiGenerationPrompt;

  bool get hasLocalAsset => localAssetPath != null;
}

/// Resuelve siluetas anatómicas estandarizadas por especialidad, especie, raza, edad y vista.
class AnatomicalDiagramResolver {
  const AnatomicalDiagramResolver();

  String _slug(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');

  /// Genera una clave determinística para caché local y Supabase Storage.
  String buildCacheKey({
    required String species,
    required String breed,
    required AgeStage ageStage,
    required ClinicalSpecialty specialty,
    required DiagramView view,
  }) {
    final s = _slug(species);
    final b = breed.trim().isEmpty ? 'generica' : _slug(breed);
    return '${s}_${b}_${ageStage.name}_${specialty.name}_${view.name}';
  }

  /// Construye un prompt médico estandarizado para generar siluetas faltantes con IA.
  String buildStandardPrompt({
    required String species,
    required String breed,
    required AgeStage ageStage,
    required ClinicalSpecialty specialty,
    required DiagramView view,
  }) {
    final specialtyFocus = switch (specialty) {
      ClinicalSpecialty.generalMedicine => 'clean external body contour',
      ClinicalSpecialty.dermatology => 'clean external skin and coat zones',
      ClinicalSpecialty.cardiology => 'thoracic silhouette highlighting heart, great vessels, and auscultation points',
      ClinicalSpecialty.dentistry => 'cranial and dental arcade diagram',
      ClinicalSpecialty.orthopedics => 'full skeletal and joint anatomy',
    };

    final ageLabel = switch (ageStage) {
      AgeStage.puppyOrYoung => 'young/juvenile',
      AgeStage.adult => 'adult',
      AgeStage.senior => 'senior',
    };

    final viewLabel = switch (view) {
      DiagramView.leftLateral => 'left lateral view',
      DiagramView.rightLateral => 'right lateral view',
      DiagramView.frontal => 'frontal view',
      DiagramView.superior => 'dorsal/top view',
    };

    final breedDesc = breed.trim().isEmpty ? '' : ' ($breed breed)';
    return 'Veterinary medical anatomical diagram, minimalist black line art (#1E293B) '
        'on pure white background (#FFFFFF), no text, no labels, no watermark. '
        'Subject: $ageLabel $species$breedDesc, $viewLabel, $specialtyFocus.';
  }

  /// Resuelve el asset local si existe en el paquete base o entrega la clave + prompt para caché/IA.
  DiagramAssetResolution resolve({
    required String species,
    String breed = '',
    AgeStage ageStage = AgeStage.adult,
    ClinicalSpecialty specialty = ClinicalSpecialty.generalMedicine,
    DiagramView view = DiagramView.leftLateral,
  }) {
    final normalizedSpecies = species.trim().toLowerCase();
    String? localPath;
    if (normalizedSpecies == 'canino' || normalizedSpecies == 'perro') {
      if (view == DiagramView.leftLateral) {
        localPath = 'assets/diagramas/perro_lateral_izquierda.jpg';
      } else if (view == DiagramView.frontal) {
        localPath = 'assets/diagramas/perro_frontal.jpg';
      }
    } else if (normalizedSpecies == 'equino' && view == DiagramView.leftLateral) {
      localPath = 'assets/diagramas/equino_lateral_izquierda.jpg';
    } else if (normalizedSpecies == 'bovino' && view == DiagramView.superior) {
      localPath = 'assets/diagramas/bovino_superior.jpg';
    }

    return DiagramAssetResolution(
      cacheKey: buildCacheKey(
        species: species,
        breed: breed,
        ageStage: ageStage,
        specialty: specialty,
        view: view,
      ),
      localAssetPath: localPath,
      aiGenerationPrompt: buildStandardPrompt(
        species: species,
        breed: breed,
        ageStage: ageStage,
        specialty: specialty,
        view: view,
      ),
    );
  }
}
