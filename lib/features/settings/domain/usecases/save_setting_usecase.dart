import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/settings_repository.dart';

class SaveSettingUseCase extends UseCase<bool, SaveSettingParams> {
  SaveSettingUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<bool>> call(SaveSettingParams params) => _repository.saveSetting(params);
}
