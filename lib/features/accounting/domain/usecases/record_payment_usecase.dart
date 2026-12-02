import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/accounting_repository.dart';

class RecordPaymentUseCase extends UseCase<RecordPaymentResult, RecordPaymentParams> {
  RecordPaymentUseCase(this._repository);

  final AccountingRepository _repository;

  @override
  Future<Result<RecordPaymentResult>> call(RecordPaymentParams params) {
    return _repository.recordPayment(params);
  }
}
