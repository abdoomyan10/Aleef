import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class GetProductUseCase extends UseCase<Product, int> {
  GetProductUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<Product>> call(int params) => _repository.getProduct(params);
}
