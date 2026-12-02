import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class ListProductMovementsUseCase extends UseCase<List<StockMovement>, int> {
  ListProductMovementsUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<List<StockMovement>>> call(int params) {
    return _repository.listProductMovements(params);
  }
}
