import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<List<Product>>> listProducts({String? query}) async {
    try {
      final q = _db.select(_db.products)..where((t) => t.deletedAt.isNull());
      final trimmed = query?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        q.where(
          (t) =>
              t.nameAr.like('%$trimmed%') |
              t.sku.like('%$trimmed%') |
              t.category.like('%$trimmed%'),
        );
      }
      q.orderBy([(t) => OrderingTerm.asc(t.nameAr)]);
      return Success(await q.get());
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Product>> getProduct(int id) async {
    try {
      final row = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
      if (row == null) return const Err(NotFoundFailure(message: 'المنتج غير موجود'));
      return Success(row);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Product>> saveProduct(SaveProductParams params) async {
    try {
      if (params.nameAr.trim().isEmpty) {
        throw AppException('اسم المنتج مطلوب', code: 'validation');
      }
      final now = DateTime.now().toUtc();
      late final int id;
      if (params.id == null) {
        id = await _db
            .into(_db.products)
            .insert(
              ProductsCompanion.insert(
                nameAr: params.nameAr.trim(),
                sku: Value(params.sku?.trim()),
                category: Value(params.category?.trim()),
                baseUnit: Value(params.baseUnit),
                packSize: Value(params.packSize?.scaled),
                sellPriceMinor: Value(params.sellPriceMinor),
                sellCurrencyId: Value(params.sellCurrencyId),
                reorderLevelQty: Value(params.reorderLevelQty),
                withdrawalPeriodDays: Value(params.withdrawalPeriodDays),
                requiresPrescription: Value(params.requiresPrescription),
                isVaccine: Value(params.isVaccine),
                doseMgPerKg: Value(params.doseMgPerKg),
                concentrationMgPerMl: Value(params.concentrationMgPerMl),
                notes: Value(params.notes?.trim()),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        id = params.id!;
        final n =
            await (_db.update(
              _db.products,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              ProductsCompanion(
                nameAr: Value(params.nameAr.trim()),
                sku: Value(params.sku?.trim()),
                category: Value(params.category?.trim()),
                baseUnit: Value(params.baseUnit),
                packSize: Value(params.packSize?.scaled),
                sellPriceMinor: Value(params.sellPriceMinor),
                sellCurrencyId: Value(params.sellCurrencyId),
                reorderLevelQty: Value(params.reorderLevelQty),
                withdrawalPeriodDays: Value(params.withdrawalPeriodDays),
                requiresPrescription: Value(params.requiresPrescription),
                isVaccine: Value(params.isVaccine),
                doseMgPerKg: Value(params.doseMgPerKg),
                concentrationMgPerMl: Value(params.concentrationMgPerMl),
                notes: Value(params.notes?.trim()),
                updatedAt: Value(now),
              ),
            );
        if (n == 0) throw NotFoundException('المنتج غير موجود');
      }
      return getProduct(id);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<Supplier>>> listSuppliers({String? query}) async {
    try {
      final q = _db.select(_db.suppliers)..where((t) => t.deletedAt.isNull());
      final trimmed = query?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        q.where((t) => t.name.like('%$trimmed%') | t.phone.like('%$trimmed%'));
      }
      q.orderBy([(t) => OrderingTerm.asc(t.name)]);
      return Success(await q.get());
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Supplier>> saveSupplier(SaveSupplierParams params) async {
    try {
      if (params.name.trim().isEmpty) {
        throw AppException('اسم المورد مطلوب', code: 'validation');
      }
      final now = DateTime.now().toUtc();
      late final int id;
      if (params.id == null) {
        id = await _db
            .into(_db.suppliers)
            .insert(
              SuppliersCompanion.insert(
                name: params.name.trim(),
                phone: Value(params.phone?.trim()),
                notes: Value(params.notes?.trim()),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        id = params.id!;
        final n =
            await (_db.update(
              _db.suppliers,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              SuppliersCompanion(
                name: Value(params.name.trim()),
                phone: Value(params.phone?.trim()),
                notes: Value(params.notes?.trim()),
                updatedAt: Value(now),
              ),
            );
        if (n == 0) throw NotFoundException('المورد غير موجود');
      }
      final row = await (_db.select(_db.suppliers)..where((t) => t.id.equals(id))).getSingle();
      return Success(row);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ReceiveStockResult>> receiveStock(ReceiveStockParams params) async {
    try {
      if (params.qty.scaled <= 0) {
        throw AppException('الكمية يجب أن تكون أكبر من صفر', code: 'validation');
      }
      final result = await _db.transaction(() async {
        final product = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(params.productId) & t.deletedAt.isNull())).getSingleOrNull();
        if (product == null) throw NotFoundException('المنتج غير موجود');

        final rate = await _latestRate(params.costCurrencyId);
        final now = params.receivedAt?.toUtc() ?? DateTime.now().toUtc();

        final batchId = await _db
            .into(_db.stockBatches)
            .insert(
              StockBatchesCompanion.insert(
                productId: params.productId,
                supplierId: Value(params.supplierId),
                lotNumber: Value(params.lotNumber?.trim()),
                expiryDate: Value(params.expiryDate?.toUtc()),
                qtyRemaining: params.qty.scaled,
                costMinor: params.costMinor,
                costCurrencyId: params.costCurrencyId,
                costRateE4: rate,
                receivedAt: now,
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        final movementId = await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                batchId: batchId,
                productId: params.productId,
                type: StockMovementType.receive,
                qtyDelta: params.qty.scaled,
                refType: const Value('receive'),
                refId: Value(batchId),
                notes: Value(params.notes?.trim()),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        return ReceiveStockResult(batchId: batchId, movementId: movementId, costRateE4: rate);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AdjustStockResult>> adjustStock(AdjustStockParams params) async {
    try {
      final reason = params.reason.trim();
      if (reason.isEmpty) {
        throw AppException('سبب التسوية إلزامي', code: 'validation');
      }
      final result = await _db.transaction(() async {
        final batch = await (_db.select(
          _db.stockBatches,
        )..where((t) => t.id.equals(params.batchId) & t.deletedAt.isNull())).getSingleOrNull();
        if (batch == null) throw NotFoundException('الدفعة غير موجودة');
        if (batch.productId != params.productId) {
          throw AppException('الدفعة لا تتبع هذا المنتج', code: 'validation');
        }

        final delta = params.countedQty.scaled - batch.qtyRemaining;
        if (delta == 0) {
          throw AppException('لا يوجد فرق للجرد', code: 'validation');
        }
        if (params.asWaste && delta >= 0) {
          throw AppException('الإتلاف يتطلب كمية أقل من المتبقي', code: 'validation');
        }

        final now = DateTime.now().toUtc();
        final newQty = params.countedQty.scaled;
        if (newQty < 0) throw AppException('الكمية لا يمكن أن تكون سالبة', code: 'validation');

        await (_db.update(_db.stockBatches)..where((t) => t.id.equals(batch.id))).write(
          StockBatchesCompanion(qtyRemaining: Value(newQty), updatedAt: Value(now)),
        );

        final movementId = await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                batchId: batch.id,
                productId: params.productId,
                type: params.asWaste ? StockMovementType.waste : StockMovementType.adjust,
                qtyDelta: delta,
                refType: Value(params.asWaste ? 'waste' : 'adjust'),
                notes: Value(reason),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        return AdjustStockResult(movementId: movementId, qtyDelta: delta, qtyRemaining: newQty);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<ProductStockOverview>>> listStockOverview({String? query}) async {
    try {
      final productsResult = await listProducts(query: query);
      if (productsResult is Err<List<Product>>) return Err(productsResult.failure);
      final products = (productsResult as Success<List<Product>>).value;
      final now = DateTime.now().toUtc();
      final out = <ProductStockOverview>[];

      for (final product in products) {
        final batches =
            await (_db.select(_db.stockBatches)
                  ..where((t) => t.productId.equals(product.id) & t.deletedAt.isNull())
                  ..orderBy([
                    (t) => OrderingTerm(expression: t.expiryDate, mode: OrderingMode.asc),
                    (t) => OrderingTerm.asc(t.id),
                  ]))
                .get();

        var total = 0;
        final batchViews = <StockBatchOverview>[];
        final productBadges = <StockBadge>{};

        for (final b in batches) {
          total += b.qtyRemaining;
          final badges = _batchBadges(b, now);
          batchViews.add(StockBatchOverview(batch: b, badges: badges));
          productBadges.addAll(badges);
        }
        if (total <= product.reorderLevelQty) {
          productBadges.add(StockBadge.low);
        }
        if (productBadges.isEmpty) productBadges.add(StockBadge.ok);

        out.add(
          ProductStockOverview(
            product: product,
            totalQtyScaled: total,
            batches: batchViews,
            badges: productBadges.toList(),
          ),
        );
      }
      return Success(out);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<StockMovement>>> listProductMovements(int productId) async {
    try {
      final rows =
          await (_db.select(_db.stockMovements)
                ..where((t) => t.productId.equals(productId))
                ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<String>> buildShortageShareText() async {
    try {
      final overview = await listStockOverview();
      if (overview is Err<List<ProductStockOverview>>) return Err(overview.failure);
      final items = (overview as Success<List<ProductStockOverview>>).value
          .where((p) => p.totalQtyScaled <= p.product.reorderLevelQty)
          .toList();
      if (items.isEmpty) return const Success('لا توجد نواقص حالياً.');
      final buf = StringBuffer('قائمة نواقص المخزون:\n');
      for (final p in items) {
        final qty = Quantity(p.totalQtyScaled).format();
        final reorder = Quantity(p.product.reorderLevelQty).format();
        buf.writeln('- ${p.product.nameAr}: المتبقي $qty / حد الطلب $reorder');
      }
      return Success(buf.toString());
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<int>> rebuildStockReminders() async {
    try {
      final now = DateTime.now().toUtc();
      final overview = await listStockOverview();
      if (overview is Err<List<ProductStockOverview>>) return Err(overview.failure);
      final items = (overview as Success<List<ProductStockOverview>>).value;

      await (_db.delete(_db.reminders)..where(
            (t) =>
                t.kind.equalsValue(ReminderKind.stock) &
                t.status.equalsValue(ReminderStatus.pending),
          ))
          .go();

      var count = 0;
      for (final p in items) {
        if (p.totalQtyScaled <= p.product.reorderLevelQty) {
          await _db
              .into(_db.reminders)
              .insert(
                RemindersCompanion.insert(
                  kind: ReminderKind.stock,
                  sourceType: ReminderSourceType.stockBatch,
                  sourceId: p.product.id,
                  fireAt: now,
                  title: 'نقص مخزون: ${p.product.nameAr}',
                  body: Value('المتبقي ${Quantity(p.totalQtyScaled).format()}'),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
          count++;
        }
        for (final b in p.batches) {
          final expiry = b.batch.expiryDate;
          if (expiry == null) continue;
          final days = expiry.difference(now).inDays;
          int? warnDays;
          if (days < 0) {
            warnDays = 0;
          } else if (days <= 7) {
            warnDays = 7;
          } else if (days <= 30) {
            warnDays = 30;
          } else if (days <= 60) {
            warnDays = 60;
          }
          if (warnDays == null) continue;
          await _db
              .into(_db.reminders)
              .insert(
                RemindersCompanion.insert(
                  kind: ReminderKind.stock,
                  sourceType: ReminderSourceType.stockBatch,
                  sourceId: b.batch.id,
                  fireAt: now,
                  title: days < 0
                      ? 'منتهي: ${p.product.nameAr}'
                      : 'صلاحية خلال $warnDays يوماً: ${p.product.nameAr}',
                  body: Value('دفعة #${b.batch.id}'),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
          count++;
        }
      }
      return Success(count);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  List<StockBadge> _batchBadges(StockBatch batch, DateTime now) {
    final badges = <StockBadge>[];
    final expiry = batch.expiryDate;
    if (expiry != null) {
      final days = expiry.difference(now).inDays;
      if (days < 0) {
        badges.add(StockBadge.expired);
      } else if (days <= 7) {
        badges.add(StockBadge.expiring7);
      } else if (days <= 30) {
        badges.add(StockBadge.expiring30);
      } else if (days <= 60) {
        badges.add(StockBadge.expiring60);
      }
    }
    return badges;
  }

  @override
  Future<Result<int>> getBaseCurrencyId() async {
    try {
      final row = await (_db.select(
        _db.currencies,
      )..where((t) => t.isBase.equals(true))).getSingleOrNull();
      if (row == null) {
        return const Err(NotFoundFailure(message: 'عملة الأساس غير موجودة'));
      }
      return Success(row.id);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<int> _latestRate(int currencyId) async {
    final row =
        await (_db.select(_db.exchangeRates)
              ..where((t) => t.currencyId.equals(currencyId))
              ..orderBy([(t) => OrderingTerm.desc(t.effectiveAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw AppException('لا يوجد سعر صرف للعملة', code: 'missing_exchange_rate');
    }
    return row.unitsPerUsdE4;
  }
}
