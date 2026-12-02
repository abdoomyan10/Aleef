import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

/// Single entry point for opening the SQLite database.
/// Swap implementation later for SQLCipher without touching call sites.
/// Named [ClinicDatabaseOpener] to avoid clashing with Drift's own type.
abstract class ClinicDatabaseOpener {
  QueryExecutor open();
}

/// Unencrypted SQLite via `sqlite3_flutter_libs`.
class SqliteDatabaseOpener implements ClinicDatabaseOpener {
  SqliteDatabaseOpener({this.dbFileName = 'aleef_clinic.sqlite', this.targetSchemaVersion = 2});

  final String dbFileName;
  final int targetSchemaVersion;

  @override
  QueryExecutor open() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, dbFileName));
      await _backupIfUpgrading(file);
      return NativeDatabase.createInBackground(file);
    });
  }

  /// Copies the DB file before Drift runs onUpgrade when user_version < target.
  Future<void> _backupIfUpgrading(File file) async {
    if (!await file.exists()) return;
    try {
      final db = raw.sqlite3.open(file.path);
      try {
        final rows = db.select('PRAGMA user_version');
        final version = rows.isEmpty ? 0 : (rows.first.columnAt(0) as int? ?? 0);
        if (version > 0 && version < targetSchemaVersion) {
          final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
          final backup = File('${file.path}.v${version}_before_v$targetSchemaVersion.$stamp.bak');
          await file.copy(backup.path);
        }
      } finally {
        db.close();
      }
    } catch (_) {
      // Backup is best-effort; opening the DB must still proceed.
    }
  }
}

/// In-memory opener for unit tests.
class MemoryDatabaseOpener implements ClinicDatabaseOpener {
  @override
  QueryExecutor open() => NativeDatabase.memory();
}
