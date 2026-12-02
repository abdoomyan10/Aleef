import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('SchemaVerifier: open at v1 then migrateAndValidate', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  test('current AppDatabase schema validates against itself', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Runs onCreate (seed) then verifies structure drift expects.
    await db.customSelect('SELECT 1').get();
    await db.validateDatabaseSchema();
  });
}
