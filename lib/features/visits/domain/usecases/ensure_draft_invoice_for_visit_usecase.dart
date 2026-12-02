import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/visits_repository.dart';

class EnsureDraftInvoiceForVisitUseCase extends UseCase<Invoice, EnsureDraftInvoiceForVisitParams> {
  EnsureDraftInvoiceForVisitUseCase(this._repository);

  final VisitsRepository _repository;

  @override
  Future<Result<Invoice>> call(EnsureDraftInvoiceForVisitParams params) {
    return _repository.ensureDraftInvoiceForVisit(params);
  }
}
