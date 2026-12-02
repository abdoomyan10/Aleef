import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/today_appointments_cubit.dart';
import 'package:template/features/appointments/presentation/pages/today_appointments_page.dart';

import '../../../../helpers/pump_app.dart';

class _MockList extends Mock implements ListAppointmentsUseCase {}

class _MockCancel extends Mock implements CancelAppointmentUseCase {}

class _MockAttend extends Mock implements MarkAppointmentAttendedUseCase {}

Appointment _sampleAppt() {
  final now = DateTime(2024, 6, 1, 10);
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

void main() {
  late _MockList list;
  late _MockCancel cancel;
  late _MockAttend attend;

  setUp(() {
    list = _MockList();
    cancel = _MockCancel();
    attend = _MockAttend();
    registerFallbackValue(const ListAppointmentsParams(today: true));
  });

  TodayAppointmentsCubit buildCubit() => TodayAppointmentsCubit(
    listAppointments: list,
    cancelAppointment: cancel,
    markAttended: attend,
  );

  testWidgets('shows loading indicator', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const TodayAppointmentsState(status: RequestStatus.loading));
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows empty message', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const TodayAppointmentsState(status: RequestStatus.success, appointments: []));
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.emptyAppointments), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows appointment card when data present', (tester) async {
    final cubit = buildCubit();
    cubit.emit(
      TodayAppointmentsState(status: RequestStatus.success, appointments: [_sampleAppt()]),
    );
    await pumpApp(tester, TodayAppointmentsPage(cubit: cubit));
    await tester.pump();
    expect(find.text('فحص الصباح'), findsOneWidget);
    await cubit.close();
  });
}
