import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/core/widgets/skeleton_box.dart';
import 'package:template/features/owners/domain/usecases/list_owners_usecase.dart';
import 'package:template/features/owners/presentation/cubit/owners_list_cubit.dart';
import 'package:template/features/owners/presentation/pages/owners_list_page.dart';
import 'package:template/features/owners/presentation/widgets/owner_list_card.dart';
import 'package:template/features/patients/domain/usecases/list_patients_by_owner_usecase.dart';
import 'package:template/features/patients/domain/usecases/list_species_usecase.dart';

import '../../../../helpers/pump_app.dart';

class _MockListOwners extends Mock implements ListOwnersUseCase {}

class _MockListPatients extends Mock implements ListPatientsByOwnerUseCase {}

class _MockListSpecies extends Mock implements ListSpeciesUseCase {}

Owner _owner({int id = 1, String name = 'أحمد', String? phone = '050'}) {
  final now = DateTime(2024, 1, 1);
  return Owner(createdAt: now, updatedAt: now, id: id, name: name, phone: phone);
}

OwnerListVm _vm({Owner? owner, List<PatientSummaryVm> patients = const []}) {
  return OwnerListVm(owner: owner ?? _owner(), patients: patients);
}

void main() {
  late _MockListOwners listOwners;
  late _MockListPatients listPatients;
  late _MockListSpecies listSpecies;

  setUp(() {
    listOwners = _MockListOwners();
    listPatients = _MockListPatients();
    listSpecies = _MockListSpecies();
    registerFallbackValue(const ListOwnersParams());
  });

  OwnersListCubit buildCubit() =>
      OwnersListCubit(listOwners: listOwners, listPatients: listPatients, listSpecies: listSpecies);

  testWidgets('shows skeleton while loading', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const OwnersListState(status: RequestStatus.loading));
    await pumpApp(tester, OwnersListPage(cubit: cubit));
    await tester.pump();
    expect(find.byType(SkeletonBox), findsWidgets);
    await cubit.close();
  });

  testWidgets('shows empty friendly message', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const OwnersListState(status: RequestStatus.success));
    await pumpApp(tester, OwnersListPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.emptyOwnersFriendly), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows owner card when data present', (tester) async {
    final cubit = buildCubit();
    final vm = _vm();
    cubit.emit(OwnersListState(status: RequestStatus.success, allVms: [vm], visibleVms: [vm]));
    await pumpApp(tester, OwnersListPage(cubit: cubit));
    await tester.pump();
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.byType(OwnerListCard), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows no results when filter empties list', (tester) async {
    final cubit = buildCubit();
    final vm = _vm();
    cubit.emit(
      OwnersListState(
        status: RequestStatus.success,
        allVms: [vm],
        visibleVms: const [],
        query: 'xyz',
      ),
    );
    await pumpApp(tester, OwnersListPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.searchNoResults), findsOneWidget);
    await cubit.close();
  });

  testWidgets('filter chip cats updates filter', (tester) async {
    final cubit = buildCubit();
    final cat = PatientSummaryVm(
      id: 1,
      name: 'ميمي',
      speciesId: 1,
      speciesName: 'قط',
      isEquine: false,
    );
    final vm = _vm(patients: [cat]);
    cubit.emit(OwnersListState(status: RequestStatus.success, allVms: [vm], visibleVms: [vm]));
    await pumpApp(tester, OwnersListPage(cubit: cubit));
    await tester.pump();
    await tester.tap(find.text(ArStrings.filterCats));
    await tester.pump();
    expect(cubit.state.filter, OwnerSpeciesFilter.cats);
    expect(cubit.state.visibleVms, isNotEmpty);
    await cubit.close();
  });
}
