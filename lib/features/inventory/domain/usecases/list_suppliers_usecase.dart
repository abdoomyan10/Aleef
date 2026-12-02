import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class ListSuppliersParams {
  const ListSuppliersParams({this.query});
  final String? query;
}

class ListSuppliersUseCase extends UseCase<List<Supplier>, ListSuppliersParams> {
  ListSuppliersUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<List<Supplier>>> call(ListSuppliersParams params) {
    return _repository.listSuppliers(query: params.query);
  }
}
