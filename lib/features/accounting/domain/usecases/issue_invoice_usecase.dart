import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/accounting_repository.dart';

class IssueInvoiceUseCase extends UseCase<IssueInvoiceResult, IssueInvoiceParams> {
  IssueInvoiceUseCase(this._repository);

  final AccountingRepository _repository;

  @override
  Future<Result<IssueInvoiceResult>> call(IssueInvoiceParams params) {
    return _repository.issueInvoice(params);
  }
}
