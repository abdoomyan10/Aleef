import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/owners_repository.dart';

class ListOwnersParams {
  const ListOwnersParams({this.query});
  final String? query;
}

class ListOwnersUseCase extends UseCase<List<Owner>, ListOwnersParams> {
  ListOwnersUseCase(this._repository);
  final OwnersRepository _repository;

  @override
  Future<Result<List<Owner>>> call(ListOwnersParams params) {
    return _repository.listOwners(query: params.query);
  }
}
