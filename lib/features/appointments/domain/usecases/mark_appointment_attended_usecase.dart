import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class MarkAppointmentAttendedParams {
  const MarkAppointmentAttendedParams(this.id);
  final int id;
}

class MarkAppointmentAttendedUseCase
    extends UseCase<MarkAppointmentAttendedResult, MarkAppointmentAttendedParams> {
  MarkAppointmentAttendedUseCase(this._repository, this._scheduler);

  final AppointmentsRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<MarkAppointmentAttendedResult>> call(MarkAppointmentAttendedParams params) async {
    final result = await _repository.markAttended(params.id);
    if (result.isSuccess) {
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
