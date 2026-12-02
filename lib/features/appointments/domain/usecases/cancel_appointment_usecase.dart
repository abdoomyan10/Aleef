import '../../../../core/database/app_database.dart'; // Appointment
import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class CancelAppointmentParams {
  const CancelAppointmentParams(this.id);
  final int id;
}

class CancelAppointmentUseCase extends UseCase<Appointment, CancelAppointmentParams> {
  CancelAppointmentUseCase(this._repository, this._scheduler);

  final AppointmentsRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<Appointment>> call(CancelAppointmentParams params) async {
    final result = await _repository.cancelAppointment(params.id);
    if (result.isSuccess) {
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
