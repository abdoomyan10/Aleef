import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/money/money_math.dart';
import '../../domain/repositories/pharmacy_repository.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  PharmacyRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<DispenseProductResult>> dispenseProduct(DispenseProductParams params) async {
    try {
      final result = await _db.transaction(() async {
        final invoice = await (_db.select(
          _db.invoices,
        )..where((t) => t.id.equals(params.invoiceId) & t.deletedAt.isNull())).getSingleOrNull();
        if (invoice == null) {
          throw NotFoundException('الفاتورة غير موجودة');
        }
        if (invoice.status != InvoiceStatus.draft) {
          throw InvoiceNotEditableException(params.invoiceId);
        }

        final product = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(params.productId) & t.deletedAt.isNull())).getSingleOrNull();
        if (product == null) {
          throw NotFoundException('المنتج غير موجود');
        }

        final requested = params.qty.scaled;
        final batches =
            await (_db.select(_db.stockBatches)
                  ..where((t) => t.productId.equals(params.productId) & t.deletedAt.isNull())
                  ..orderBy([
                    (t) => OrderingTerm(expression: t.expiryDate, mode: OrderingMode.asc),
                    (t) => OrderingTerm(expression: t.id, mode: OrderingMode.asc),
                  ]))
                .get();

        final positiveBatches = [
          for (final b in batches)
            if (b.qtyRemaining > 0) b,
        ];

        var remaining = requested;
        var available = 0;
        for (final b in positiveBatches) {
          available += b.qtyRemaining;
        }
        if (available < remaining) {
          throw InsufficientStockException(
            productId: params.productId,
            requestedScaled: requested,
            availableScaled: available,
          );
        }

        final movementIds = <int>[];
        var totalCostBase = 0;
        final now = DateTime.now().toUtc();

        for (final batch in positiveBatches) {
          if (remaining <= 0) break;
          final batchQty = batch.qtyRemaining;
          final take = remaining < batchQty ? remaining : batchQty;

          await (_db.update(_db.stockBatches)..where((t) => t.id.equals(batch.id))).write(
            StockBatchesCompanion(qtyRemaining: Value(batchQty - take), updatedAt: Value(now)),
          );

          final lineCostMinor = (batch.costMinor * take) ~/ Quantity.scale;
          totalCostBase += MoneyMath.toBase(
            amountMinor: lineCostMinor,
            unitsPerUsdE4: batch.costRateE4,
            fromDecimalPlaces: 2,
          );

          final movId = await _db
              .into(_db.stockMovements)
              .insert(
                StockMovementsCompanion.insert(
                  batchId: batch.id,
                  productId: params.productId,
                  type: StockMovementType.dispense,
                  qtyDelta: -take,
                  refType: const Value('invoice'),
                  refId: Value(params.invoiceId),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
          movementIds.add(movId);
          remaining -= take;
        }

        final lineTotal = (params.unitPriceMinor * requested) ~/ Quantity.scale;
        final itemId = await _db
            .into(_db.invoiceItems)
            .insert(
              InvoiceItemsCompanion.insert(
                invoiceId: params.invoiceId,
                kind: InvoiceItemKind.product,
                description: params.description ?? product.nameAr,
                productId: Value(params.productId),
                qty: Value(requested),
                unitPriceMinor: params.unitPriceMinor,
                lineTotalMinor: lineTotal,
                costBaseMinor: Value(totalCostBase),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        await _recalculateDraftTotals(params.invoiceId);
        return DispenseProductResult(invoiceItemId: itemId, movementIds: movementIds);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<void> _recalculateDraftTotals(int invoiceId) async {
    final items = await (_db.select(
      _db.invoiceItems,
    )..where((t) => t.invoiceId.equals(invoiceId) & t.deletedAt.isNull())).get();
    var subtotal = 0;
    for (final i in items) {
      subtotal += i.lineTotalMinor;
    }
    final invoice = await (_db.select(
      _db.invoices,
    )..where((t) => t.id.equals(invoiceId))).getSingle();
    final total = MoneyMath.applyDiscount(
      subtotalMinor: subtotal,
      discountMinor: invoice.discountMinor,
    );
    await (_db.update(_db.invoices)..where((t) => t.id.equals(invoiceId))).write(
      InvoicesCompanion(
        subtotalMinor: Value(subtotal),
        totalMinor: Value(total),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }
}
