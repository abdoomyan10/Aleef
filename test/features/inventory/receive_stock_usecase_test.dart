import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/receive_stock_usecase.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late InventoryRepositoryImpl repo;
  late FakeReminderScheduler scheduler;
  late ReceiveStockUseCase useCase;

  setUp(() async {
    db = await openTestDatabase();
    repo = InventoryRepositoryImpl(db);
    scheduler = FakeReminderScheduler();
    useCase = ReceiveStockUseCase(repo, scheduler);
  });

  tearDown(() => db.close());

  test('receive creates batch+movement and qty_remaining == SUM(movements)', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(nameAr: 'دواء', createdAt: Value(now), updatedAt: Value(now)),
        );

    final result = await useCase(
      ReceiveStockParams(
        productId: productId,
        qty: const Quantity(500),
        costMinor: 100,
        costCurrencyId: usd.id,
        expiryDate: now.add(const Duration(days: 40)),
      ),
    );
    expect(result.isSuccess, isTrue);
    expect(scheduler.rebuildCalls, 1);

    final batch = await (db.select(
      db.stockBatches,
    )..where((t) => t.productId.equals(productId))).getSingle();
    final movements = await (db.select(
      db.stockMovements,
    )..where((t) => t.productId.equals(productId))).get();
    final sum = movements.fold<int>(0, (s, m) => s + m.qtyDelta);
    expect(batch.qtyRemaining, sum);
    expect(movements.single.type, StockMovementType.receive);
    expect(batch.costRateE4, 10000);
  });
}
