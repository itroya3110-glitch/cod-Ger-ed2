import 'package:dio/dio.dart';

/// Servicio desacoplado de asistencia anatómica/diagnóstica con IA (OpenAI).
class VetAiService {
  VetAiService({Dio? dio, this.apiKey = ''}) : _dio = dio ?? Dio();

  final Dio _dio;
  final String apiKey;

  /// Consulta apoyo anatómico; degrada con gracia si no hay API key o red.
  Future<String> askAnatomicalSupport({
    required String species,
    required String clinicalQuery,
  }) async {
    if (apiKey.trim().isEmpty) {
      return 'Asistente IA en modo offline: configura OPENAI_API_KEY para consultas en línea.';
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.openai.com/v1/chat/completions',
        options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
        data: {
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content': 'Eres un asistente de anatomía veterinaria conciso para $species.',
            },
            {'role': 'user', 'content': clinicalQuery},
          ],
        },
      );
      final choices = response.data?['choices'] as List<dynamic>?;
      final first = choices?.firstOrNull as Map<String, dynamic>?;
      final message = first?['message'] as Map<String, dynamic>?;
      return (message?['content'] as String?) ?? 'Sin respuesta del modelo.';
    } catch (_) {
      return 'Sin conexión para consultar IA. La consulta clínica continúa disponible offline.';
    }
  }
}
