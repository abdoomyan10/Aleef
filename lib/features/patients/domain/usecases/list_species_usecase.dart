import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/patients_repository.dart';

class ListSpeciesUseCase extends UseCase<List<SpeciesRow>, NoParams> {
  ListSpeciesUseCase(this._repository);
  final PatientsRepository _repository;

  @override
  Future<Result<List<SpeciesRow>>> call(NoParams params) => _repository.listSpecies();
}
