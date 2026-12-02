import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Single entry point for opening the SQLite database.
/// Swap implementation later for SQLCipher without touching call sites.
/// Named [ClinicDatabaseOpener] to avoid clashing with Drift's own type.
abstract class ClinicDatabaseOpener {
  QueryExecutor open();
}

/// Unencrypted SQLite via `sqlite3_flutter_libs`.
class SqliteDatabaseOpener implements ClinicDatabaseOpener {
  SqliteDatabaseOpener({this.dbFileName = 'aleef_clinic.sqlite'});

  final String dbFileName;

  @override
  QueryExecutor open() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, dbFileName));
      return NativeDatabase.createInBackground(file);
    });
  }
}

/// In-memory opener for unit tests.
class MemoryDatabaseOpener implements ClinicDatabaseOpener {
  @override
  QueryExecutor open() => NativeDatabase.memory();
}
