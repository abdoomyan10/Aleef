import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/patients_repository.dart';

class ListPatientsByOwnerUseCase extends UseCase<List<Patient>, int> {
  ListPatientsByOwnerUseCase(this._repository);
  final PatientsRepository _repository;

  @override
  Future<Result<List<Patient>>> call(int params) => _repository.listByOwner(params);
}
