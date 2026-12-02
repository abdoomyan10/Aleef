import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/owners_repository.dart';

class GetOwnerUseCase extends UseCase<Owner, int> {
  GetOwnerUseCase(this._repository);
  final OwnersRepository _repository;

  @override
  Future<Result<Owner>> call(int params) => _repository.getOwner(params);
}
