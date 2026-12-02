import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/patients_repository.dart';

class SavePatientUseCase extends UseCase<Patient, SavePatientParams> {
  SavePatientUseCase(this._repository);
  final PatientsRepository _repository;

  @override
  Future<Result<Patient>> call(SavePatientParams params) => _repository.savePatient(params);
}
