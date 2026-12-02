import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class SavePrescriptionUseCase extends UseCase<PrescriptionDetails, SavePrescriptionParams> {
  SavePrescriptionUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<PrescriptionDetails>> call(SavePrescriptionParams params) {
    return _repository.savePrescription(params);
  }
}
