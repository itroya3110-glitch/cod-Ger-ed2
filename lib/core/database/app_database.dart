import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Base de datos local offline-first de VetET con migraciones versionadas
/// y cola de sincronización (`sync_queue`).
class AppDatabase extends GeneratedDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await customStatement('''
            CREATE TABLE IF NOT EXISTS sync_queue (
              id TEXT PRIMARY KEY,
              entity_type TEXT NOT NULL,
              entity_id TEXT NOT NULL,
              operation TEXT NOT NULL,
              payload_json TEXT NOT NULL,
              status TEXT NOT NULL DEFAULT 'pending',
              retry_count INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Futuras migraciones versionadas (v1 -> v2, etc.)
        },
      );

  /// Encola una operación offline para sincronización posterior con Supabase.
  Future<void> enqueueSync({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customInsert(
      'INSERT OR REPLACE INTO sync_queue '
      '(id, entity_type, entity_id, operation, payload_json, status, retry_count, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, 0, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(entityType),
        Variable.withString(entityId),
        Variable.withString(operation),
        Variable.withString(payloadJson),
        Variable.withString('pending'),
        Variable.withInt(now),
        Variable.withInt(now),
      ],
    );
  }

  /// Abre la base de datos SQLite local en el directorio de documentos.
  static Future<AppDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'vetet_local.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(file));
  }
}
