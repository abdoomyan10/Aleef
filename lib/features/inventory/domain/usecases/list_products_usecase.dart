import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class ListProductsParams {
  const ListProductsParams({this.query});
  final String? query;
}

class ListProductsUseCase extends UseCase<List<Product>, ListProductsParams> {
  ListProductsUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<List<Product>>> call(ListProductsParams params) {
    return _repository.listProducts(query: params.query);
  }
}
