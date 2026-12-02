import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class SaveAppointmentUseCase extends UseCase<SaveAppointmentResult, SaveAppointmentParams> {
  SaveAppointmentUseCase(this._repository, this._scheduler);

  final AppointmentsRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<SaveAppointmentResult>> call(SaveAppointmentParams params) async {
    final result = await _repository.saveAppointment(params);
    if (result.isSuccess) {
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
