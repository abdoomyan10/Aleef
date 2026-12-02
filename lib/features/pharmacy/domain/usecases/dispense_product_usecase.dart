import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class DispenseProductUseCase extends UseCase<DispenseProductResult, DispenseProductParams> {
  DispenseProductUseCase(this._repository);

  final PharmacyRepository _repository;

  @override
  Future<Result<DispenseProductResult>> call(DispenseProductParams params) {
    return _repository.dispenseProduct(params);
  }
}
