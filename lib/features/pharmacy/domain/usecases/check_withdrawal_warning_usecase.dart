import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class CheckWithdrawalWarningUseCase
    extends UseCase<WithdrawalWarning?, CheckWithdrawalWarningParams> {
  CheckWithdrawalWarningUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<WithdrawalWarning?>> call(CheckWithdrawalWarningParams params) {
    return _repository.checkWithdrawalWarning(params);
  }
}
