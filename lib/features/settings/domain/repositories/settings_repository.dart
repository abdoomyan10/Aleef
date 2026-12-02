import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/result.dart';

class SaveSettingParams {
  const SaveSettingParams({required this.key, required this.value});

  final String key;
  final String value;
}

abstract class SettingsRepository {
  Future<Result<String?>> getSetting(String key);
  Future<Result<bool>> saveSetting(SaveSettingParams params);
  Future<Result<Map<AppointmentType, int>>> getAppointmentDurations();
}
