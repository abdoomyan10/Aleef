import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class ListAppointmentsUseCase extends UseCase<List<Appointment>, ListAppointmentsParams> {
  ListAppointmentsUseCase(this._repository);

  final AppointmentsRepository _repository;

  @override
  Future<Result<List<Appointment>>> call(ListAppointmentsParams params) {
    return _repository.listAppointments(params);
  }
}
