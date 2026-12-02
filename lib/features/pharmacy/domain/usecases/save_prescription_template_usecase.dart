import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class SavePrescriptionTemplateUseCase
    extends UseCase<PrescriptionTemplateDetails, SavePrescriptionTemplateParams> {
  SavePrescriptionTemplateUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<PrescriptionTemplateDetails>> call(SavePrescriptionTemplateParams params) {
    return _repository.savePrescriptionTemplate(params);
  }
}
