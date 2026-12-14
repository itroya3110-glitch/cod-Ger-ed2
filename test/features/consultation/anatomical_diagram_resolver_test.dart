import 'package:flutter_test/flutter_test.dart';
import 'package:vetet/features/consultation/domain/anatomical_diagram_resolver.dart';

void main() {
  const resolver = AnatomicalDiagramResolver();

  test('genera clave determinística y resuelve asset base de Canino', () {
    final res = resolver.resolve(
      species: 'Canino',
      breed: 'Bulldog Francés',
      ageStage: AgeStage.adult,
      specialty: ClinicalSpecialty.cardiology,
      view: DiagramView.leftLateral,
    );

    expect(
      res.cacheKey,
      'canino_bulldog_franc_s_adult_cardiology_leftLateral',
    );
    expect(res.hasLocalAsset, isTrue);
    expect(res.localAssetPath, 'assets/diagramas/perro_lateral_izquierda.jpg');
    expect(res.aiGenerationPrompt, contains('heart'));
  });

  test('para especie o vista sin asset base entrega prompt estandarizado para caché/IA', () {
    final res = resolver.resolve(
      species: 'Felino',
      breed: 'Siamés',
      ageStage: AgeStage.puppyOrYoung,
      specialty: ClinicalSpecialty.dentistry,
      view: DiagramView.frontal,
    );

    expect(res.hasLocalAsset, isFalse);
    expect(res.aiGenerationPrompt, contains('young/juvenile Felino (Siamés breed)'));
    expect(res.aiGenerationPrompt, contains('dental arcade'));
  });
}
