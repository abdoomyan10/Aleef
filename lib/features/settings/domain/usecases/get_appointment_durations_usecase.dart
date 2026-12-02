import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/settings_repository.dart';

class GetAppointmentDurationsUseCase extends UseCase<Map<AppointmentType, int>, NoParams> {
  GetAppointmentDurationsUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<Map<AppointmentType, int>>> call(NoParams params) {
    return _repository.getAppointmentDurations();
  }
}
