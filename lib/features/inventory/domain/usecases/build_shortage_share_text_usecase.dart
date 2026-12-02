import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class BuildShortageShareTextUseCase extends UseCase<String, NoParams> {
  BuildShortageShareTextUseCase(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<String>> call(NoParams params) {
    return _repository.buildShortageShareText();
  }
}
