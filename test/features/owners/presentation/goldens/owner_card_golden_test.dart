import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/features/owners/presentation/cubit/owners_list_cubit.dart';
import 'package:template/features/owners/presentation/widgets/owner_list_card.dart';

import '../../../../helpers/load_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadCairoFonts);

  testWidgets('owner list card light golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final now = DateTime(2024);
    final vm = OwnerListVm(
      owner: Owner(createdAt: now, updatedAt: now, id: 1, name: 'أحمد العلي', phone: '0501234567'),
      patients: [
        PatientSummaryVm(id: 1, name: 'ميمي', speciesId: 1, speciesName: 'قط', isEquine: false),
        PatientSummaryVm(id: 2, name: 'روكي', speciesId: 2, speciesName: 'كلب', isEquine: false),
      ],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
        child: OwnerListCard(vm: vm, query: 'أحمد'),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(OwnerListCard), matchesGoldenFile('owner_card_light.png'));
    await expectLater(
      find.byType(OwnerListCard),
      matchesGoldenFile('../../../../../docs/screens/owners-patients/owner_card_light.png'),
    );
  });
}
