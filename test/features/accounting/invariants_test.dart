import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/features/accounting/data/repositories/accounting_repository_impl.dart';
import 'package:template/features/accounting/domain/repositories/accounting_repository.dart';
import 'package:template/features/accounting/domain/usecases/issue_invoice_usecase.dart';
import 'package:template/features/accounting/domain/usecases/record_payment_usecase.dart';
import 'package:template/features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/pharmacy/domain/repositories/pharmacy_repository.dart';
import 'package:template/features/pharmacy/domain/usecases/dispense_product_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = await openTestDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  test('qty_remaining == SUM(movements) after receive+dispense', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'م', createdAt: Value(now), updatedAt: Value(now)));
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
          ProductsCompanion.insert(nameAr: 'دواء', createdAt: Value(now), updatedAt: Value(now)),
        );
    final batchId = await db
        .into(db.stockBatches)
        .insert(
          StockBatchesCompanion.insert(
            productId: productId,
            qtyRemaining: 0,
            costMinor: 100,
            costCurrencyId: usd.id,
            costRateE4: 10000,
            receivedAt: now,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    await db.transaction(() async {
      await (db.update(db.stockBatches)..where((t) => t.id.equals(batchId))).write(
        const StockBatchesCompanion(qtyRemaining: Value(1000)),
      );
      await db
          .into(db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              batchId: batchId,
              productId: productId,
              type: StockMovementType.receive,
              qtyDelta: 1000,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    });

    final dispense = DispenseProductUseCase(PharmacyRepositoryImpl(db));
    await dispense(
      DispenseProductParams(
        invoiceId: invoiceId,
        productId: productId,
        qty: const Quantity(350),
        unitPriceMinor: 100,
      ),
    );

    final batch = await (db.select(
      db.stockBatches,
    )..where((t) => t.id.equals(batchId))).getSingle();
    final movements = await (db.select(
      db.stockMovements,
    )..where((t) => t.batchId.equals(batchId))).get();
    var sumDelta = 0;
    for (final m in movements) {
      sumDelta += m.qtyDelta;
    }
    expect(batch.qtyRemaining, sumDelta);
  });

  test('SUM(applied) ≤ total', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'م', createdAt: Value(now), updatedAt: Value(now)));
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
    await db
        .into(db.invoiceItems)
        .insert(
          InvoiceItemsCompanion.insert(
            invoiceId: invoiceId,
            kind: InvoiceItemKind.service,
            description: 'خدمة',
            unitPriceMinor: 500,
            lineTotalMinor: 500,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final repo = AccountingRepositoryImpl(db);
    await IssueInvoiceUseCase(repo)(IssueInvoiceParams(invoiceId: invoiceId));
    await RecordPaymentUseCase(repo)(
      RecordPaymentParams(
        invoiceId: invoiceId,
        currencyId: usd.id,
        amountMinor: 200,
        rateE4: 10000,
      ),
    );
    await RecordPaymentUseCase(repo)(
      RecordPaymentParams(
        invoiceId: invoiceId,
        currencyId: usd.id,
        amountMinor: 300,
        rateE4: 10000,
      ),
    );

    final invoice = await (db.select(
      db.invoices,
    )..where((t) => t.id.equals(invoiceId))).getSingle();
    final payments = await (db.select(
      db.payments,
    )..where((t) => t.invoiceId.equals(invoiceId))).get();
    var sumApplied = 0;
    for (final p in payments) {
      sumApplied += p.appliedMinor;
    }
    expect(sumApplied <= invoice.totalMinor, isTrue);
    expect(sumApplied, 500);
  });
}
