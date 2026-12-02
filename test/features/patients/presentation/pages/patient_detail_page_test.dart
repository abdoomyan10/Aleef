import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/patients/domain/repositories/patients_repository.dart';
import 'package:template/features/patients/domain/usecases/get_patient_usecase.dart';
import 'package:template/features/patients/presentation/cubit/patient_detail_cubit.dart';
import 'package:template/features/patients/presentation/pages/patient_detail_page.dart';
import 'package:template/features/patients/presentation/widgets/patient_hero_header.dart';
import 'package:template/features/visits/domain/usecases/get_visit_usecase.dart';
import 'package:template/features/visits/domain/usecases/list_patient_visits_usecase.dart';
import 'package:template/features/visits/domain/usecases/list_patient_weights_usecase.dart';

import '../../../../helpers/pump_app.dart';

class _MockGetPatient extends Mock implements GetPatientUseCase {}

class _MockListVisits extends Mock implements ListPatientVisitsUseCase {}

class _MockListWeights extends Mock implements ListPatientWeightsUseCase {}

class _MockListAppts extends Mock implements ListAppointmentsUseCase {}

class _MockGetVisit extends Mock implements GetVisitUseCase {}

PatientDetails _details() {
  final now = DateTime(2024, 1, 1);
  return PatientDetails(
    patient: Patient(createdAt: now, updatedAt: now, id: 1, ownerId: 1, speciesId: 1, name: 'ميمي'),
    species: SpeciesRow(createdAt: now, updatedAt: now, id: 1, nameAr: 'قط', isEquine: false),
  );
}

void main() {
  late PatientDetailCubit cubit;

  setUp(() {
    cubit = PatientDetailCubit(
      getPatient: _MockGetPatient(),
      listVisits: _MockListVisits(),
      listWeights: _MockListWeights(),
      listAppointments: _MockListAppts(),
      getVisit: _MockGetVisit(),
    );
  });

  tearDown(() async => cubit.close());

  testWidgets('shows tabs and hero; no allergy card', (tester) async {
    cubit.emit(
      PatientDetailState(
        status: RequestStatus.success,
        details: _details(),
        visitsStatus: RequestStatus.success,
        weightsStatus: RequestStatus.success,
      ),
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, PatientDetailPage(patientId: 1, cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byType(PatientHeroHeader), findsOneWidget);
    expect(find.text('ميمي'), findsWidgets);
    expect(find.text(ArStrings.tabOverview), findsOneWidget);
    expect(find.text(ArStrings.tabVisits), findsOneWidget);
    expect(find.text(ArStrings.tabWeight), findsOneWidget);
    expect(find.text(ArStrings.tabInfo), findsOneWidget);
    expect(find.textContaining('حساس'), findsNothing);

    final infoTab = find.text(ArStrings.tabInfo);
    await tester.ensureVisible(infoTab);
    await tester.tap(infoTab);
    await tester.pumpAndSettle();
    expect(find.text(ArStrings.sectionBasic), findsOneWidget);
  });
}
