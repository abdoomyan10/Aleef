import '../../../../core/errors/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/appointments_repository.dart';

class CheckAppointmentConflictUseCase
    extends UseCase<AppointmentConflictResult, CheckAppointmentConflictParams> {
  CheckAppointmentConflictUseCase(this._repository);

  final AppointmentsRepository _repository;

  @override
  Future<Result<AppointmentConflictResult>> call(CheckAppointmentConflictParams params) {
    return _repository.checkConflict(params);
  }
}
