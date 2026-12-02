import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/database_opener.dart';

Future<AppDatabase> openTestDatabase() async {
  final db = AppDatabase.open(MemoryDatabaseOpener());
  // Ensure migrations/seed run
  await db.customSelect('SELECT 1').get();
  return db;
}
