import 'package:dio/dio.dart';

/// Cliente HTTP para conectar VetET con la API MySQL en cPanel.
class VetEtApiClient {
  VetEtApiClient({
    Dio? dio,
    this.baseUrl = 'https://veterinaria.ilionsystems.com/api.php',
  }) : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));

  final Dio _dio;
  final String baseUrl;

  Future<List<Map<String, dynamic>>> fetchTutors() async {
    final res = await _dio.get<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'tutores'},
    );
    final items = res.data?['items'] as List<dynamic>? ?? const [];
    return items.cast<Map<String, dynamic>>();
  }

  Future<String?> createTutor({
    required String fullName,
    String? email,
    String? phone,
    String? address,
    String? postalCode,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'tutores'},
      data: {
        'nombre_completo': fullName,
        'correo': email,
        'telefono': phone,
        'direccion': address,
        'codigo_postal': postalCode,
      },
    );
    return res.data?['id'] as String?;
  }

  Future<List<Map<String, dynamic>>> fetchConsultations() async {
    final res = await _dio.get<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'consultas'},
    );
    final items = res.data?['items'] as List<dynamic>? ?? const [];
    return items.cast<Map<String, dynamic>>();
  }

  Future<String?> createConsultation({
    required int urgencyScore,
    required double weight,
    required int heartRate,
    required int respRate,
    required double temperatureC,
    required String mucosas,
    required String pulse,
    required String motilityLeft,
    required String motilityRight,
    required String clinicalNotes,
    required String diagnosis,
    required double totalCharges,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'consultas'},
      data: {
        'urgencia_escala': urgencyScore,
        'peso_registro': weight,
        'frecuencia_cardiaca': heartRate,
        'frecuencia_respiratoria': respRate,
        'temperatura_c': temperatureC,
        'mucosas': mucosas,
        'pulso': pulse.toLowerCase(),
        'motilidad_izq': motilityLeft.split(' ').first.toLowerCase(),
        'motilidad_der': motilityRight.split(' ').first.toLowerCase(),
        'notas_clinicas': clinicalNotes,
        'diagnostico_resumen_dueno': diagnosis,
        'total_cargos': totalCharges,
        'estado_pago': 'pendiente',
      },
    );
    return res.data?['id'] as String?;
  }
}
