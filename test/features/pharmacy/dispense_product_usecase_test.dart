import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import 'package:template/features/pharmacy/domain/repositories/pharmacy_repository.dart';
import 'package:template/features/pharmacy/domain/usecases/dispense_product_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DispenseProductUseCase useCase;

  setUp(() async {
    db = await openTestDatabase();
    useCase = DispenseProductUseCase(PharmacyRepositoryImpl(db));
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int invoiceId, int productId})> seedStock({
    required int qtyScaled,
    int? secondBatchQty,
  }) async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final invoiceId = await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerId: ownerId,
            currencyId: usd.id,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'مضاد حيوي',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.stockBatches)
        .insert(
          StockBatchesCompanion.insert(
            productId: productId,
            qtyRemaining: qtyScaled,
            costMinor: 200,
            costCurrencyId: usd.id,
            costRateE4: 10000,
            receivedAt: now,
            expiryDate: Value(now.add(const Duration(days: 30))),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    if (secondBatchQty != null) {
      await db
          .into(db.stockBatches)
          .insert(
            StockBatchesCompanion.insert(
              productId: productId,
              qtyRemaining: secondBatchQty,
              costMinor: 250,
              costCurrencyId: usd.id,
              costRateE4: 10000,
              receivedAt: now,
              expiryDate: Value(now.add(const Duration(days: 10))),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }
    return (invoiceId: invoiceId, productId: productId);
  }

  test('FEFO dispenses earliest expiry first', () async {
    final seeded = await seedStock(qtyScaled: 500, secondBatchQty: 300);
    final result = await useCase(
      DispenseProductParams(
        invoiceId: seeded.invoiceId,
        productId: seeded.productId,
        qty: const Quantity(200),
        unitPriceMinor: 500,
      ),
    );
    expect(result.isSuccess, isTrue);

    final batches =
        await (db.select(db.stockBatches)
              ..where((t) => t.productId.equals(seeded.productId))
              ..orderBy([(t) => OrderingTerm.asc(t.expiryDate)]))
            .get();
    expect(batches.first.qtyRemaining, 100);
    expect(batches.last.qtyRemaining, 500);
  });

  test('insufficient stock rolls back', () async {
    final seeded = await seedStock(qtyScaled: 100);
    final result = await useCase(
      DispenseProductParams(
        invoiceId: seeded.invoiceId,
        productId: seeded.productId,
        qty: const Quantity(250),
        unitPriceMinor: 500,
      ),
    );
    expect(result, isA<Err>());
    expect(result.failureOrNull?.code, 'insufficient_stock');

    final items = await (db.select(
      db.invoiceItems,
    )..where((t) => t.invoiceId.equals(seeded.invoiceId))).get();
    expect(items, isEmpty);

    final batch = await (db.select(
      db.stockBatches,
    )..where((t) => t.productId.equals(seeded.productId))).getSingle();
    expect(batch.qtyRemaining, 100);
  });
}
