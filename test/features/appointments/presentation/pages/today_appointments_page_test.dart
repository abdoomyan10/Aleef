import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/core/widgets/skeleton_box.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/get_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/today_appointments_cubit.dart';
import 'package:template/features/appointments/presentation/pages/today_appointments_page.dart';
import 'package:template/features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import 'package:template/features/owners/domain/usecases/get_owner_usecase.dart';
import 'package:template/features/patients/domain/usecases/get_patient_usecase.dart';
import 'package:template/features/settings/domain/usecases/get_setting_usecase.dart';

import '../../../../helpers/fake_reminder_scheduler.dart';
import '../../../../helpers/pump_app.dart';

class _MockList extends Mock implements ListAppointmentsUseCase {}

class _MockCancel extends Mock implements CancelAppointmentUseCase {}

class _MockAttend extends Mock implements MarkAppointmentAttendedUseCase {}

class _MockGetAppointment extends Mock implements GetAppointmentUseCase {}

class _MockSave extends Mock implements SaveAppointmentUseCase {}

class _MockGetPatient extends Mock implements GetPatientUseCase {}

class _MockGetOwner extends Mock implements GetOwnerUseCase {}

class _MockGetSetting extends Mock implements GetSettingUseCase {}

class _MockStock extends Mock implements ListStockOverviewUseCase {}

Appointment _sampleAppt() {
  final now = DateTime(2024, 6, 5, 10);
  return Appointment(
    createdAt: now,
    updatedAt: now,
    id: 1,
    patientId: 1,
    ownerId: 1,
    startAt: now,
    title: 'فحص الصباح',
    isCompleted: false,
    type: AppointmentType.checkup,
    status: AppointmentStatus.scheduled,
  );
}

DayAppointmentVm _sampleVm() {
  return DayAppointmentVm(
    appointment: _sampleAppt(),
    patientName: 'ميمي',
    ownerName: 'أحمد',
    speciesName: 'قط',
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

  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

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
    registerFallbackValue(const ListAppointmentsParams(today: true));
    registerFallbackValue(const GetSettingParams('doctor_name'));
    registerFallbackValue(const ListStockOverviewParams());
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
    reminderScheduler: FakeReminderScheduler(),
    now: () => DateTime(2024, 6, 5, 9),
  );

  testWidgets('shows skeleton while loading', (tester) async {
    final cubit = buildCubit();
    cubit.emit(
      TodayAppointmentsState(status: RequestStatus.loading, selectedDay: DateTime(2024, 6, 5)),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.byType(SkeletonBox), findsWidgets);
    await cubit.close();
  });

  testWidgets('shows empty message', (tester) async {
    final cubit = buildCubit();
    cubit.emit(
      TodayAppointmentsState(
        status: RequestStatus.success,
        selectedDay: DateTime(2024, 6, 5),
        appointments: const [],
        dayItems: const [],
      ),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.emptyAppointmentsFriendly), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows timeline when data present', (tester) async {
    final vm = _sampleVm();
    final cubit = buildCubit();
    cubit.emit(
      TodayAppointmentsState(
        status: RequestStatus.success,
        selectedDay: DateTime(2024, 6, 5),
        appointments: [vm.appointment],
        dayItems: [vm],
        nextUp: vm,
        summary: const TodaySummary(total: 1, waiting: 1),
      ),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.text('ميمي'), findsWidgets);
    expect(find.text(ArStrings.nextUp), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows error with retry', (tester) async {
    final cubit = buildCubit();
    cubit.emit(
      const TodayAppointmentsState(status: RequestStatus.failed, errorMessage: 'فشل التحميل'),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.text('فشل التحميل'), findsOneWidget);
    expect(find.text(ArStrings.retry), findsOneWidget);
    await cubit.close();
  });

  testWidgets('selecting another day calls selectDay', (tester) async {
    final cubit = buildCubit();
    when(() => list(any())).thenAnswer((_) async => const Success([]));
    when(() => getSetting(any())).thenAnswer((_) async => const Success(null));
    when(() => stock(any())).thenAnswer((_) async => const Success([]));

    cubit.emit(
      TodayAppointmentsState(
        status: RequestStatus.success,
        selectedDay: DateTime(2024, 6, 5),
        weekAppointmentDays: {DateTime(2024, 6, 5)},
      ),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();

    // Tap day cell for the 6th (Thursday in that week starting Sunday 2nd)
    await tester.tap(find.text('6'));
    await tester.pump();
    expect(cubit.state.selectedDay, DateTime(2024, 6, 6));
    await cubit.close();
  });
}
