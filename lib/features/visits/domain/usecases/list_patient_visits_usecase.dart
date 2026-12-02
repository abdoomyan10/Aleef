import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class ListPatientVisitsUseCase extends UseCase<List<Visit>, int> {
  ListPatientVisitsUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<List<Visit>>> call(int params) {
    return _repository.listPatientVisits(params);
  }
}
