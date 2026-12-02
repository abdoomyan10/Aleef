import '../../../../core/database/app_database.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/result.dart';

class SaveProductParams {
  const SaveProductParams({
    this.id,
    required this.nameAr,
    this.sku,
    this.category,
    this.baseUnit = 'unit',
    this.packSize,
    required this.sellPriceMinor,
    this.sellCurrencyId,
    this.reorderLevelQty = 0,
    this.withdrawalPeriodDays,
    this.requiresPrescription = false,
    this.isVaccine = false,
    this.doseMgPerKg,
    this.concentrationMgPerMl,
    this.notes,
  });

  final int? id;
  final String nameAr;
  final String? sku;
  final String? category;
  final String baseUnit;
  final Quantity? packSize;
  final int sellPriceMinor;
  final int? sellCurrencyId;
  final int reorderLevelQty;
  final int? withdrawalPeriodDays;
  final bool requiresPrescription;
  final bool isVaccine;
  final double? doseMgPerKg;
  final double? concentrationMgPerMl;
  final String? notes;
}

class SaveSupplierParams {
  const SaveSupplierParams({this.id, required this.name, this.phone, this.notes});

  final int? id;
  final String name;
  final String? phone;
  final String? notes;
}

class ReceiveStockParams {
  const ReceiveStockParams({
    required this.productId,
    required this.qty,
    required this.costMinor,
    required this.costCurrencyId,
    this.supplierId,
    this.lotNumber,
    this.expiryDate,
    this.receivedAt,
    this.notes,
  });

  final int productId;
  final Quantity qty;
  final int costMinor;
  final int costCurrencyId;
  final int? supplierId;
  final String? lotNumber;
  final DateTime? expiryDate;
  final DateTime? receivedAt;
  final String? notes;
}

class ReceiveStockResult {
  const ReceiveStockResult({
    required this.batchId,
    required this.movementId,
    required this.costRateE4,
  });

  final int batchId;
  final int movementId;
  final int costRateE4;
}

class AdjustStockParams {
  const AdjustStockParams({
    required this.productId,
    required this.batchId,
    required this.countedQty,
    required this.reason,
    this.asWaste = false,
  });

  final int productId;
  final int batchId;

  /// Physical count (×100). Delta = counted - remaining.
  final Quantity countedQty;
  final String reason;
  final bool asWaste;
}

class AdjustStockResult {
  const AdjustStockResult({
    required this.movementId,
    required this.qtyDelta,
    required this.qtyRemaining,
  });

  final int movementId;
  final int qtyDelta;
  final int qtyRemaining;
}

enum StockBadge { ok, low, expiring60, expiring30, expiring7, expired }

class StockBatchOverview {
  const StockBatchOverview({required this.batch, required this.badges});

  final StockBatch batch;
  final List<StockBadge> badges;
}

class ProductStockOverview {
  const ProductStockOverview({
    required this.product,
    required this.totalQtyScaled,
    required this.batches,
    required this.badges,
  });

  final Product product;
  final int totalQtyScaled;
  final List<StockBatchOverview> batches;
  final List<StockBadge> badges;
}

abstract class InventoryRepository {
  Future<Result<List<Product>>> listProducts({String? query});
  Future<Result<Product>> getProduct(int id);
  Future<Result<Product>> saveProduct(SaveProductParams params);

  Future<Result<List<Supplier>>> listSuppliers({String? query});
  Future<Result<Supplier>> saveSupplier(SaveSupplierParams params);

  Future<Result<ReceiveStockResult>> receiveStock(ReceiveStockParams params);
  Future<Result<AdjustStockResult>> adjustStock(AdjustStockParams params);

  Future<Result<List<ProductStockOverview>>> listStockOverview({String? query});
  Future<Result<List<StockMovement>>> listProductMovements(int productId);
  Future<Result<String>> buildShortageShareText();
  Future<Result<int>> rebuildStockReminders();
  Future<Result<int>> getBaseCurrencyId();
}
