import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class SaveSupplierUseCase extends UseCase<Supplier, SaveSupplierParams> {
  SaveSupplierUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<Supplier>> call(SaveSupplierParams params) {
    return _repository.saveSupplier(params);
  }
}
