import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class SaveVisitUseCase extends UseCase<VisitDetails, SaveVisitParams> {
  SaveVisitUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<VisitDetails>> call(SaveVisitParams params) {
    return _repository.saveVisit(params);
  }
}
