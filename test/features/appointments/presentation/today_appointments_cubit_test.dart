import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/errors/failure.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/today_appointments_cubit.dart';

class _MockList extends Mock implements ListAppointmentsUseCase {}

class _MockCancel extends Mock implements CancelAppointmentUseCase {}

class _MockAttend extends Mock implements MarkAppointmentAttendedUseCase {}

void main() {
  late _MockList list;
  late _MockCancel cancel;
  late _MockAttend attend;

  setUp(() {
    list = _MockList();
    cancel = _MockCancel();
    attend = _MockAttend();
    registerFallbackValue(const ListAppointmentsParams(today: true));
    registerFallbackValue(const CancelAppointmentParams(0));
    registerFallbackValue(const MarkAppointmentAttendedParams(0));
  });

  TodayAppointmentsCubit buildCubit() => TodayAppointmentsCubit(
    listAppointments: list,
    cancelAppointment: cancel,
    markAttended: attend,
  );

  blocTest<TodayAppointmentsCubit, TodayAppointmentsState>(
    'load emits loading then success',
    build: () {
      when(() => list(any())).thenAnswer((_) async => const Success(<Appointment>[]));
      return buildCubit();
    },
    act: (c) => c.load(),
    expect: () => [
      isA<TodayAppointmentsState>().having((s) => s.status, 's', RequestStatus.loading),
      isA<TodayAppointmentsState>().having((s) => s.status, 's', RequestStatus.success),
    ],
  );

  blocTest<TodayAppointmentsCubit, TodayAppointmentsState>(
    'load emits failed',
    build: () {
      when(() => list(any())).thenAnswer((_) async => const Err(DatabaseFailure(message: 'e')));
      return buildCubit();
    },
    act: (c) => c.load(),
    expect: () => [
      isA<TodayAppointmentsState>().having((s) => s.status, 's', RequestStatus.loading),
      isA<TodayAppointmentsState>().having((s) => s.status, 's', RequestStatus.failed),
    ],
  );
}
