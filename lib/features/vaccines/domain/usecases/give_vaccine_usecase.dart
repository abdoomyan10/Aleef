import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/vaccines_repository.dart';

class GiveVaccineUseCase extends UseCase<GiveVaccineResult, GiveVaccineParams> {
  GiveVaccineUseCase(this._repository);

  final VaccinesRepository _repository;

  @override
  Future<Result<GiveVaccineResult>> call(GiveVaccineParams params) {
    return _repository.giveVaccine(params);
  }
}
