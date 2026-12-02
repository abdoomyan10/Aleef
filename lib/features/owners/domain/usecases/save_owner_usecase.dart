import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/owners_repository.dart';

class SaveOwnerUseCase extends UseCase<Owner, SaveOwnerParams> {
  SaveOwnerUseCase(this._repository);
  final OwnersRepository _repository;

  @override
  Future<Result<Owner>> call(SaveOwnerParams params) => _repository.saveOwner(params);
}
