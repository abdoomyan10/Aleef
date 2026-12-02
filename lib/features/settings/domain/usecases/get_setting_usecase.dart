import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/settings_repository.dart';

class GetSettingParams {
  const GetSettingParams(this.key);
  final String key;
}

class GetSettingUseCase extends UseCase<String?, GetSettingParams> {
  GetSettingUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<String?>> call(GetSettingParams params) => _repository.getSetting(params.key);
}
