import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class SuggestVisitTextUseCase extends UseCase<VisitTextSuggestion, int> {
  SuggestVisitTextUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<VisitTextSuggestion>> call(int params) {
    return _repository.suggestVisitText(params);
  }
}
