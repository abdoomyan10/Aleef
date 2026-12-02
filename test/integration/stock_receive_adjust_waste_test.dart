import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/adjust_stock_usecase.dart';
import 'package:template/features/inventory/domain/usecases/receive_stock_usecase.dart';

import 'helpers/fake_reminder_scheduler.dart';
import 'helpers/integration_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ReceiveStockUseCase receive;
  late AdjustStockUseCase adjust;

  setUp(() async {
    db = await openMemoryDb();
    final repo = InventoryRepositoryImpl(db);
    final scheduler = FakeReminderScheduler();
    receive = ReceiveStockUseCase(repo, scheduler);
    adjust = AdjustStockUseCase(repo, scheduler);
  });

  tearDown(() => db.close());

  Future<void> expectInvariant(int productId) async {
    final batches = await (db.select(
      db.stockBatches,
    )..where((t) => t.productId.equals(productId) & t.deletedAt.isNull())).get();
    for (final b in batches) {
      final mov = await (db.select(db.stockMovements)..where((t) => t.batchId.equals(b.id))).get();
      final sum = mov.fold<int>(0, (s, m) => s + m.qtyDelta);
      expect(b.qtyRemaining, sum, reason: 'batch ${b.id}');
    }
  }

  test('receive → adjust → waste keeps qty_remaining == SUM(movements)', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(nameAr: 'منتج', createdAt: Value(now), updatedAt: Value(now)),
        );

    final received = await receive(
      ReceiveStockParams(
        productId: productId,
        qty: const Quantity(1000),
        costMinor: 50,
        costCurrencyId: usd.id,
      ),
    );
    expect(received.isSuccess, isTrue);
    final batchId = received.valueOrNull!.batchId;
    await expectInvariant(productId);

    final adjusted = await adjust(
      AdjustStockParams(
        productId: productId,
        batchId: batchId,
        countedQty: const Quantity(700),
        reason: 'جرد',
      ),
    );
    expect(adjusted.isSuccess, isTrue);
    await expectInvariant(productId);

    final wasted = await adjust(
      AdjustStockParams(
        productId: productId,
        batchId: batchId,
        countedQty: const Quantity(500),
        reason: 'إتلاف',
        asWaste: true,
      ),
    );
    expect(wasted.isSuccess, isTrue);
    final wasteMov = await (db.select(
      db.stockMovements,
    )..where((t) => t.batchId.equals(batchId) & t.type.equalsValue(StockMovementType.waste))).get();
    expect(wasteMov, isNotEmpty);
    await expectInvariant(productId);
  });
}
