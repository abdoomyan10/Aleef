import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class GetAppointmentUseCase extends UseCase<Appointment, int> {
  GetAppointmentUseCase(this._repository);

  final AppointmentsRepository _repository;

  @override
  Future<Result<Appointment>> call(int params) => _repository.getAppointment(params);
}
