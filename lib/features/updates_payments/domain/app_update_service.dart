import 'package:dio/dio.dart';

/// Información de una nueva versión disponible de la APK.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.hasUpdate,
  });

  final String latestVersion;
  final String downloadUrl;
  final bool hasUpdate;
}

/// Servicio de auto-actualización para distribución por APK directo.
class AppUpdateService {
  AppUpdateService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<AppUpdateInfo?> checkForUpdate({
    required String currentVersion,
    required String manifestUrl,
  }) async {
    if (manifestUrl.trim().isEmpty) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(manifestUrl);
      final latest = res.data?['version'] as String? ?? currentVersion;
      final url = res.data?['apk_url'] as String? ?? '';
      return AppUpdateInfo(
        latestVersion: latest,
        downloadUrl: url,
        hasUpdate: latest != currentVersion && url.isNotEmpty,
      );
    } catch (_) {
      return null;
    }
  }
}
