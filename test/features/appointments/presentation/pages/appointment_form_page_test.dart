import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/check_appointment_conflict_usecase.dart';
import 'package:template/features/appointments/domain/usecases/get_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/appointment_form_cubit.dart';
import 'package:template/features/appointments/presentation/pages/appointment_form_page.dart';
import 'package:template/features/appointments/presentation/widgets/searchable_entity_picker.dart';
import 'package:template/features/owners/domain/usecases/list_owners_usecase.dart';
import 'package:template/features/patients/domain/usecases/list_patients_by_owner_usecase.dart';

import '../../../../helpers/pump_app.dart';

class _MockGet extends Mock implements GetAppointmentUseCase {}

class _MockSave extends Mock implements SaveAppointmentUseCase {}

class _MockConflict extends Mock implements CheckAppointmentConflictUseCase {}

class _MockOwners extends Mock implements ListOwnersUseCase {}

class _MockPatients extends Mock implements ListPatientsByOwnerUseCase {}

Owner _owner({int id = 1, String name = 'أحمد'}) {
  final now = DateTime(2024, 1, 1);
  return Owner(createdAt: now, updatedAt: now, id: id, name: name);
}

Appointment _appt() {
  final now = DateTime(2024, 6, 1, 10);
  return Appointment(
    createdAt: now,
    updatedAt: now,
    id: 7,
    patientId: 2,
    ownerId: 1,
    startAt: now,
    title: 'متابعة لقاحات',
    isCompleted: false,
    type: AppointmentType.followUp,
    status: AppointmentStatus.scheduled,
  );
}

void main() {
  late _MockGet getAppt;
  late _MockSave save;
  late _MockConflict conflict;
  late _MockOwners owners;
  late _MockPatients patients;

  setUp(() {
    getAppt = _MockGet();
    save = _MockSave();
    conflict = _MockConflict();
    owners = _MockOwners();
    patients = _MockPatients();
    registerFallbackValue(const ListOwnersParams());
    registerFallbackValue(
      SaveAppointmentParams(patientId: 1, ownerId: 1, startAt: DateTime(2024), title: 't'),
    );
    registerFallbackValue(
      CheckAppointmentConflictParams(
        startAt: DateTime(2024),
        endAt: DateTime(2024, 1, 1, 1),
        type: AppointmentType.checkup,
      ),
    );
  });

  AppointmentFormCubit buildCubit() => AppointmentFormCubit(
    getAppointment: getAppt,
    saveAppointment: save,
    checkConflict: conflict,
    listOwners: owners,
    listPatientsByOwner: patients,
  );

  testWidgets('shows owner picker on new form', (tester) async {
    when(() => owners(any())).thenAnswer((_) async => Success([_owner()]));
    final cubit = buildCubit();
    cubit.emit(AppointmentFormState(loadStatus: RequestStatus.success, owners: [_owner()]));
    await pumpApp(tester, AppointmentFormPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.selectOwner), findsOneWidget);
    expect(find.byType(SearchableEntityPicker<Owner>), findsOneWidget);
    await cubit.close();
  });

  testWidgets('edit mode shows appointment title after load', (tester) async {
    final appt = _appt();
    when(() => owners(any())).thenAnswer((_) async => Success([_owner()]));
    when(() => getAppt(7)).thenAnswer((_) async => Success(appt));
    when(() => patients(1)).thenAnswer((_) async => const Success(<Patient>[]));

    final cubit = buildCubit();
    await cubit.load(appointmentId: 7);
    await pumpApp(tester, AppointmentFormPage(appointmentId: 7, cubit: cubit));
    await tester.pump();

    expect(find.text(ArStrings.editAppointment), findsOneWidget);
    expect(find.text('متابعة لقاحات'), findsOneWidget);
    await cubit.close();
  });
}
