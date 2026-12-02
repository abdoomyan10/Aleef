import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/patients_repository.dart';

class ListBreedsUseCase extends UseCase<List<Breed>, int> {
  ListBreedsUseCase(this._repository);
  final PatientsRepository _repository;

  @override
  Future<Result<List<Breed>>> call(int params) => _repository.listBreeds(params);
}
