# VetET — Gestión Veterinaria Offline-First

Aplicación modular en Flutter que unifica gestión multi-clínica SaaS, consultas offline-first en 4 pasos, diagramas anatómicos, PDF/ticket térmico de 58 mm y asistencia IA.

## Cómo compilar nuevas versiones de la APK

```powershell
cd C:\src\apk_mejoradas\app
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Cómo correr en navegador (desarrollo)

```powershell
cd C:\src\apk_mejoradas\app
flutter run -d web-server --web-port 8080
```

## Migraciones de base de datos (Drift)

El esquema local vive en `lib/core/database/app_database.dart`. Para evolucionar la APK:
1. Incrementa `schemaVersion`.
2. Agrega el bloque `if (from < N)` dentro de `onUpgrade` en `MigrationStrategy`.
3. Agrega una prueba unitaria de migración antes de compilar la nueva APK.

## Cómo agregar nuevos módulos

Crea una carpeta dentro de `lib/features/<nuevo_modulo>/` con subcarpetas `data/`, `domain/` y `presentation/`, registra su ruta en `lib/app/router/app_router.dart` y añade su flag en `lib/app/config/app_config.dart`.
