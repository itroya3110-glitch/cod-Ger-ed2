import 'package:dio/dio.dart';

/// Cliente HTTP para conectar VetET con la API MySQL en cPanel.
class VetEtApiClient {
  VetEtApiClient({
    Dio? dio,
    this.baseUrl = 'https://veterinaria.ilionsystems.com/api.php',
  }) : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));

  final Dio _dio;
  final String baseUrl;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'auth_login'},
      data: {'correo': email, 'password': password},
    );
    return (res.data?['user'] as Map<String, dynamic>?) ?? const {};
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'clinicAdmin',
    String? clinicName,
    String? phone,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'auth_register'},
      data: {
        'nombre_completo': fullName,
        'correo': email,
        'password': password,
        'rol': role,
        'nombre_clinica': clinicName,
        'telefono': phone,
      },
    );
    return (res.data?['user'] as Map<String, dynamic>?) ?? const {};
  }

  Future<List<Map<String, dynamic>>> fetchPatients({String? tutorId}) async {
    final params = <String, dynamic>{'action': 'animales'};
    if (tutorId != null && tutorId.isNotEmpty) {
      params['tutor_id'] = tutorId;
    }
    final res = await _dio.get<Map<String, dynamic>>(
      baseUrl,
      queryParameters: params,
    );
    final items = res.data?['items'] as List<dynamic>? ?? const [];
    return items.cast<Map<String, dynamic>>();
  }

  Future<String?> createPatient({
    required String tutorId,
    required String name,
    required String species,
    String? breed,
    String? sex,
    String? ageText,
    double? weight,
    String? notes,
    String? clinicId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      baseUrl,
      queryParameters: {'action': 'animales'},
      data: {
        'tutor_id': tutorId,
        if (clinicId != null && clinicId.isNotEmpty) 'clinica_id': clinicId,
        'nombre': name,
        'especie': species,
        'raza': breed,
        'sexo': sex,
        'edad_texto': ageText,
        'peso_actual': weight,
        'caracteristicas': notes,
      },
    );
    return res.data?['id'] as String?;
  }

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
