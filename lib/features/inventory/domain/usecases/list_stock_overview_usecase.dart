import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class ListStockOverviewParams {
  const ListStockOverviewParams({this.query});
  final String? query;
}

class ListStockOverviewUseCase
    extends UseCase<List<ProductStockOverview>, ListStockOverviewParams> {
  ListStockOverviewUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<List<ProductStockOverview>>> call(ListStockOverviewParams params) {
    return _repository.listStockOverview(query: params.query);
  }
}
