import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/vaccines/data/repositories/vaccines_repository_impl.dart';
import 'package:template/features/vaccines/domain/repositories/vaccines_repository.dart';
import 'package:template/features/vaccines/domain/usecases/give_vaccine_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late GiveVaccineUseCase useCase;

  setUp(() async {
    db = await openTestDatabase();
    useCase = GiveVaccineUseCase(VaccinesRepositoryImpl(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('creates record, stock movement, next_due and reminder', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final cat = await (db.select(db.species)..where((t) => t.nameAr.equals('قط'))).getSingle();
    final vaccine = await (db.select(
      db.vaccines,
    )..where((t) => t.nameAr.equals('داء الكلب'))).getSingle();

    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final patientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: cat.id,
            name: 'مشمش',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'لقاح كلب',
            isVaccine: const Value(true),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.stockBatches)
        .insert(
          StockBatchesCompanion.insert(
            productId: productId,
            qtyRemaining: 500,
            costMinor: 100,
            costCurrencyId: usd.id,
            costRateE4: 10000,
            receivedAt: now,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final givenAt = DateTime.utc(2026, 1, 1);
    final result = await useCase(
      GiveVaccineParams(
        patientId: patientId,
        vaccineId: vaccine.id,
        givenAt: givenAt,
        productId: productId,
        qty: const Quantity(100),
      ),
    );

    expect(result.isSuccess, isTrue);
    final value = result.valueOrNull!;
    expect(value.nextDueDate, DateTime.utc(2027, 1, 1));
    expect(value.reminderId, isNotNull);

    final batch = await (db.select(
      db.stockBatches,
    )..where((t) => t.productId.equals(productId))).getSingle();
    expect(batch.qtyRemaining, 400);

    final movements = await (db.select(
      db.stockMovements,
    )..where((t) => t.productId.equals(productId))).get();
    expect(movements.length, 1);
    expect(movements.first.type, StockMovementType.dispense);

    final reminders = await (db.select(
      db.reminders,
    )..where((t) => t.id.equals(value.reminderId!))).get();
    expect(reminders.single.kind, ReminderKind.vaccine);
  });
}
