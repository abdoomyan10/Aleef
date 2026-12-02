import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class CheckAllergyConflictUseCase
    extends UseCase<List<AllergyConflict>, CheckAllergyConflictParams> {
  CheckAllergyConflictUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<List<AllergyConflict>>> call(CheckAllergyConflictParams params) {
    return _repository.checkAllergyConflict(params);
  }
}
