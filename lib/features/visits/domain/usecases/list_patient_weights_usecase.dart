import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class ListPatientWeightsUseCase extends UseCase<List<PatientWeight>, int> {
  ListPatientWeightsUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<List<PatientWeight>>> call(int params) {
    return _repository.listPatientWeights(params);
  }
}
