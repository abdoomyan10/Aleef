import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/usecase/usecase.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/patients/domain/repositories/patients_repository.dart';
import 'package:template/features/patients/domain/usecases/get_patient_usecase.dart';
import 'package:template/features/patients/domain/usecases/list_breeds_usecase.dart';
import 'package:template/features/patients/domain/usecases/list_species_usecase.dart';
import 'package:template/features/patients/domain/usecases/save_patient_usecase.dart';
import 'package:template/features/patients/presentation/cubit/patient_form_cubit.dart';
import 'package:template/features/patients/presentation/pages/patient_form_page.dart';

import '../../../../helpers/pump_app.dart';

class _MockGetPatient extends Mock implements GetPatientUseCase {}

class _MockSavePatient extends Mock implements SavePatientUseCase {}

class _MockListSpecies extends Mock implements ListSpeciesUseCase {}

class _MockListBreeds extends Mock implements ListBreedsUseCase {}

SpeciesRow _species({required int id, required String name, bool equine = false}) {
  final now = DateTime(2024);
  return SpeciesRow(createdAt: now, updatedAt: now, id: id, nameAr: name, isEquine: equine);
}

Breed _breed({required int id, required int speciesId, required String name}) {
  final now = DateTime(2024);
  return Breed(createdAt: now, updatedAt: now, id: id, speciesId: speciesId, nameAr: name);
}

void main() {
  late _MockGetPatient getPatient;
  late _MockSavePatient savePatient;
  late _MockListSpecies listSpecies;
  late _MockListBreeds listBreeds;

  setUp(() {
    getPatient = _MockGetPatient();
    savePatient = _MockSavePatient();
    listSpecies = _MockListSpecies();
    listBreeds = _MockListBreeds();
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SavePatientParams(ownerId: 1, speciesId: 1, name: 'x'));
  });

  PatientFormCubit buildCubit() => PatientFormCubit(
    getPatient: getPatient,
    savePatient: savePatient,
    listSpecies: listSpecies,
    listBreeds: listBreeds,
  );

  testWidgets('hides equine section for non-equine species', (tester) async {
    final cat = _species(id: 1, name: 'قط');
    final cubit = buildCubit();
    cubit.emit(
      PatientFormState(
        loadStatus: RequestStatus.success,
        species: [cat],
        selectedSpeciesId: cat.id,
      ),
    );
    await pumpApp(tester, PatientFormPage(ownerId: 1, cubit: cubit));
    await tester.pumpAndSettle();
    expect(cubit.state.isEquineSelected, isFalse);
    expect(find.byKey(const Key('equine-section')), findsNothing);
    await cubit.close();
  });

  testWidgets('shows equine section when equine species selected', (tester) async {
    final horse = _species(id: 2, name: 'حصان', equine: true);
    final cubit = buildCubit();
    cubit.emit(
      PatientFormState(
        loadStatus: RequestStatus.success,
        species: [horse],
        selectedSpeciesId: horse.id,
      ),
    );
    await pumpApp(tester, PatientFormPage(ownerId: 1, cubit: cubit));
    await tester.pumpAndSettle();
    expect(cubit.state.isEquineSelected, isTrue);
    expect(find.byKey(const Key('equine-section')), findsOneWidget);
    expect(find.text(ArStrings.passportNo), findsOneWidget);
    await cubit.close();
  });

  testWidgets('breed list loads for selected species', (tester) async {
    final cat = _species(id: 1, name: 'قط');
    when(() => listSpecies(any())).thenAnswer((_) async => Success([cat]));
    when(() => listBreeds(any())).thenAnswer(
      (_) async => Success([
        _breed(id: 1, speciesId: 1, name: 'شيرازي'),
        _breed(id: 2, speciesId: 1, name: 'سيامي'),
      ]),
    );

    final cubit = buildCubit();
    await cubit.load();
    expect(cubit.state.breeds.map((b) => b.nameAr), containsAll(['شيرازي', 'سيامي']));
    await cubit.close();
  });
}
