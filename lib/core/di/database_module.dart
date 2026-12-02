import 'package:get_it/get_it.dart';

import '../database/app_database.dart';
import '../database/database_opener.dart';

/// Registers database dependencies. Swap [ClinicDatabaseOpener] for SQLCipher later.
abstract final class DatabaseModule {
  static Future<void> register(GetIt getIt, {ClinicDatabaseOpener? opener}) async {
    final resolvedOpener = opener ?? SqliteDatabaseOpener();
    getIt.registerSingleton<ClinicDatabaseOpener>(resolvedOpener);
    final db = AppDatabase.open(resolvedOpener);
    getIt.registerSingleton<AppDatabase>(db);
  }
}
