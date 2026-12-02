import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class SaveProductUseCase extends UseCase<Product, SaveProductParams> {
  SaveProductUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<Product>> call(SaveProductParams params) {
    return _repository.saveProduct(params);
  }
}
