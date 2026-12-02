import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/patients_repository.dart';

class GetPatientUseCase extends UseCase<PatientDetails, int> {
  GetPatientUseCase(this._repository);
  final PatientsRepository _repository;

  @override
  Future<Result<PatientDetails>> call(int params) => _repository.getPatient(params);
}
