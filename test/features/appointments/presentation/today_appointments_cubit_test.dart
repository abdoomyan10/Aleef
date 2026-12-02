import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/failure.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/get_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/today_appointments_cubit.dart';
import 'package:template/features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import 'package:template/features/owners/domain/usecases/get_owner_usecase.dart';
import 'package:template/features/patients/domain/usecases/get_patient_usecase.dart';
import 'package:template/features/settings/domain/usecases/get_setting_usecase.dart';

import '../../../helpers/fake_reminder_scheduler.dart';

class _MockList extends Mock implements ListAppointmentsUseCase {}

class _MockCancel extends Mock implements CancelAppointmentUseCase {}

class _MockAttend extends Mock implements MarkAppointmentAttendedUseCase {}

class _MockGetAppointment extends Mock implements GetAppointmentUseCase {}

class _MockSave extends Mock implements SaveAppointmentUseCase {}

class _MockGetPatient extends Mock implements GetPatientUseCase {}

class _MockGetOwner extends Mock implements GetOwnerUseCase {}

class _MockGetSetting extends Mock implements GetSettingUseCase {}

class _MockStock extends Mock implements ListStockOverviewUseCase {}

Appointment _appt({
  required int id,
  required DateTime start,
  AppointmentStatus status = AppointmentStatus.scheduled,
  DateTime? end,
}) {
  return Appointment(
    createdAt: start,
    updatedAt: start,
    id: id,
    patientId: 1,
    ownerId: 1,
    startAt: start,
    endAt: end,
    title: 'موعد $id',
    isCompleted: status == AppointmentStatus.attended || status == AppointmentStatus.completed,
    type: AppointmentType.checkup,
    status: status,
  );
}

void main() {
  late _MockList list;
  late _MockCancel cancel;
  late _MockAttend attend;
  late _MockGetAppointment getAppointment;
  late _MockSave save;
  late _MockGetPatient getPatient;
  late _MockGetOwner getOwner;
  late _MockGetSetting getSetting;
  late _MockStock stock;
  late FakeReminderScheduler scheduler;
  final fixedNow = DateTime(2024, 6, 5, 10, 0);

  setUp(() {
    list = _MockList();
    cancel = _MockCancel();
    attend = _MockAttend();
    getAppointment = _MockGetAppointment();
    save = _MockSave();
    getPatient = _MockGetPatient();
    getOwner = _MockGetOwner();
    getSetting = _MockGetSetting();
    stock = _MockStock();
    scheduler = FakeReminderScheduler();

    registerFallbackValue(const ListAppointmentsParams(today: true));
    registerFallbackValue(const CancelAppointmentParams(0));
    registerFallbackValue(const MarkAppointmentAttendedParams(0));
    registerFallbackValue(const GetSettingParams('doctor_name'));
    registerFallbackValue(const ListStockOverviewParams());
    registerFallbackValue(
      SaveAppointmentParams(patientId: 1, ownerId: 1, startAt: fixedNow, title: 't'),
    );

    when(() => getSetting(any())).thenAnswer((_) async => const Success(null));
    when(() => stock(any())).thenAnswer((_) async => const Success([]));
    when(() => getPatient(any())).thenAnswer((_) async => const Err(NotFoundFailure(message: 'x')));
    when(() => getOwner(any())).thenAnswer((_) async => const Err(NotFoundFailure(message: 'x')));
  });

  TodayAppointmentsCubit buildCubit() => TodayAppointmentsCubit(
    listAppointments: list,
    cancelAppointment: cancel,
    markAttended: attend,
    getAppointment: getAppointment,
    saveAppointment: save,
    getPatient: getPatient,
    getOwner: getOwner,
    getSetting: getSetting,
    listStockOverview: stock,
    reminderScheduler: scheduler,
    now: () => fixedNow,
  );

  void stubDayAndWeek(List<Appointment> dayItems, {List<Appointment>? weekItems}) {
    when(() => list(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.first as ListAppointmentsParams;
      final start = params.rangeStart;
      final end = params.rangeEnd;
      if (start != null && end != null && end.difference(start).inDays >= 7) {
        return Success(weekItems ?? dayItems);
      }
      return Success(dayItems);
    });
  }

  blocTest<TodayAppointmentsCubit, TodayAppointmentsState>(
    'load emits loading then success with summary',
    build: () {
      final a1 = _appt(id: 1, start: DateTime(2024, 6, 5, 11));
      final a2 = _appt(id: 2, start: DateTime(2024, 6, 5, 9), status: AppointmentStatus.attended);
      stubDayAndWeek([a1, a2]);
      return buildCubit();
    },
    act: (c) => c.load(),
    expect: () => [
      isA<TodayAppointmentsState>().having((s) => s.status, 's', RequestStatus.loading),
      isA<TodayAppointmentsState>()
          .having((s) => s.status, 's', RequestStatus.success)
          .having((s) => s.summary.total, 'total', 2)
          .having((s) => s.summary.waiting, 'waiting', 1)
          .having((s) => s.summary.done, 'done', 1)
          .having((s) => s.nextUp?.appointment.id, 'next', 1),
    ],
  );

  blocTest<TodayAppointmentsCubit, TodayAppointmentsState>(
    'selectDay changes selectedDay',
    build: () {
      stubDayAndWeek(const []);
      return buildCubit();
    },
    seed: () =>
        TodayAppointmentsState(status: RequestStatus.success, selectedDay: DateTime(2024, 6, 5)),
    act: (c) => c.selectDay(DateTime(2024, 6, 6)),
    verify: (c) {
      expect(c.state.selectedDay, DateTime(2024, 6, 6));
      expect(c.state.status, RequestStatus.success);
    },
  );

  blocTest<TodayAppointmentsCubit, TodayAppointmentsState>(
    'markAttended sets lastVisitId before refresh',
    build: () {
      stubDayAndWeek(const []);
      when(() => attend(any())).thenAnswer(
        (_) async => Success(
          MarkAppointmentAttendedResult(
            appointment: _appt(id: 1, start: fixedNow, status: AppointmentStatus.attended),
            visitId: 99,
          ),
        ),
      );
      return buildCubit();
    },
    act: (c) async {
      var saw = false;
      final sub = c.stream.listen((s) {
        if (s.lastVisitId == 99) saw = true;
      });
      await c.markAttended(1);
      await sub.cancel();
      expect(saw, isTrue);
    },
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
