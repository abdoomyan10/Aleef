import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/adjust_stock_usecase.dart';
import 'package:template/features/inventory/domain/usecases/receive_stock_usecase.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late InventoryRepositoryImpl repo;
  late AdjustStockUseCase adjust;
  late ReceiveStockUseCase receive;

  setUp(() async {
    db = await openTestDatabase();
    repo = InventoryRepositoryImpl(db);
    final scheduler = FakeReminderScheduler();
    adjust = AdjustStockUseCase(repo, scheduler);
    receive = ReceiveStockUseCase(repo, scheduler);
  });

  tearDown(() => db.close());

  Future<({int productId, int batchId})> seed() async {
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final now = DateTime.now().toUtc();
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'منتج',
            reorderLevelQty: const Value(100),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final r = await receive(
      ReceiveStockParams(
        productId: productId,
        qty: const Quantity(1000),
        costMinor: 50,
        costCurrencyId: usd.id,
      ),
    );
    return (productId: productId, batchId: r.valueOrNull!.batchId);
  }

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

  test('adjust keeps qty_remaining == SUM(movements)', () async {
    final s = await seed();
    final result = await adjust(
      AdjustStockParams(
        productId: s.productId,
        batchId: s.batchId,
        countedQty: const Quantity(700),
        reason: 'جرد دوري',
      ),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull!.qtyDelta, -300);
    await expectInvariant(s.productId);
  });

  test('waste keeps qty_remaining == SUM(movements)', () async {
    final s = await seed();
    final result = await adjust(
      AdjustStockParams(
        productId: s.productId,
        batchId: s.batchId,
        countedQty: const Quantity(800),
        reason: 'تلف',
        asWaste: true,
      ),
    );
    expect(result.isSuccess, isTrue);
    final mov =
        await (db.select(db.stockMovements)..where(
              (t) => t.batchId.equals(s.batchId) & t.type.equalsValue(StockMovementType.waste),
            ))
            .get();
    expect(mov, isNotEmpty);
    await expectInvariant(s.productId);
  });
}
