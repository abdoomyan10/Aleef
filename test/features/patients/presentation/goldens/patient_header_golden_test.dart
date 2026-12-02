import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/features/patients/domain/repositories/patients_repository.dart';
import 'package:template/features/patients/presentation/widgets/patient_hero_header.dart';

import '../../../../helpers/load_fonts.dart';

PatientDetails _details() {
  final now = DateTime(2024);
  return PatientDetails(
    patient: Patient(
      createdAt: now,
      updatedAt: now,
      id: 1,
      ownerId: 1,
      speciesId: 1,
      name: 'ميمي',
      sex: 'female',
      birthDate: DateTime(2021, 6, 1),
    ),
    species: SpeciesRow(createdAt: now, updatedAt: now, id: 1, nameAr: 'قط', isEquine: false),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadCairoFonts);

  for (final entry in [('light', AppTheme.lightTheme), ('dark', AppTheme.darkTheme)]) {
    final name = entry.$1;
    final theme = entry.$2;

    testWidgets('patient header $name golden', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) => MaterialApp(
            theme: theme,
            locale: const Locale('ar'),
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: child),
            ),
          ),
          child: PatientHeroHeader(
            details: _details(),
            ageLabel: '3 سنة',
            lastWeightKg: 4.5,
            onEdit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PatientHeroHeader),
        matchesGoldenFile('patient_header_$name.png'),
      );
      await expectLater(
        find.byType(PatientHeroHeader),
        matchesGoldenFile('../../../../../docs/screens/owners-patients/patient_header_$name.png'),
      );
    });
  }
}
