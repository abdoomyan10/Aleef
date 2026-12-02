import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class ListPrescriptionTemplatesUseCase
    extends UseCase<List<PrescriptionTemplateDetails>, NoParams> {
  ListPrescriptionTemplatesUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<List<PrescriptionTemplateDetails>>> call(NoParams params) {
    return _repository.listPrescriptionTemplates();
  }
}
