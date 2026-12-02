import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';

import 'helpers/integration_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('data survives close and reopen of file database', () async {
    final file = await tempDbFile();

    final db1 = await openFileDb(file);
    final now = DateTime.now().toUtc();
    final ownerId = await db1
        .into(db1.owners)
        .insert(
          OwnersCompanion.insert(
            name: 'مالك دائم',
            phone: const Value('0900000000'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db1.close();

    final db2 = await openFileDb(file);
    addTearDown(() => db2.close());

    final owner = await (db2.select(db2.owners)..where((t) => t.id.equals(ownerId))).getSingle();
    expect(owner.name, 'مالك دائم');
    expect(owner.phone, '0900000000');

    final currencies = await db2.select(db2.currencies).get();
    expect(currencies, isNotEmpty);
  });
}
