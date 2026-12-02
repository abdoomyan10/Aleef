import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class GetVisitUseCase extends UseCase<VisitDetails, int> {
  GetVisitUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<VisitDetails>> call(int params) => _repository.getVisit(params);
}
