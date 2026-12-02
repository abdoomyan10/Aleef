import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/result.dart';

class DispenseProductParams {
  const DispenseProductParams({
    required this.invoiceId,
    required this.productId,
    required this.qty,
    required this.unitPriceMinor,
    this.description,
  });

  final int invoiceId;
  final int productId;
  final Quantity qty;
  final int unitPriceMinor;
  final String? description;
}

class DispenseProductResult {
  const DispenseProductResult({required this.invoiceItemId, required this.movementIds});

  final int invoiceItemId;
  final List<int> movementIds;
}

abstract class PharmacyRepository {
  Future<Result<DispenseProductResult>> dispenseProduct(DispenseProductParams params);
}

class BatchAllocation {
  const BatchAllocation({required this.batchId, required this.qty, required this.costBaseMinor});

  final int batchId;
  final Quantity qty;
  final int costBaseMinor;
}
