import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/core/widgets/gradient_button.dart';
import 'package:template/core/widgets/soft_card.dart';
import 'package:template/core/widgets/status_chip.dart';

import '../../../helpers/load_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadCairoFonts);

  Future<void> pumpThemed(WidgetTester tester, {required ThemeData theme, required Widget child}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('ar'),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    );
  }

  for (final entry in [('light', AppTheme.lightTheme), ('dark', AppTheme.darkTheme)]) {
    final name = entry.$1;
    final theme = entry.$2;

    testWidgets('GradientButton $name golden', (tester) async {
      await pumpThemed(
        tester,
        theme: theme,
        child: SizedBox(
          width: 220,
          child: GradientButton(label: 'حفظ', onPressed: () {}),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(GradientButton),
        matchesGoldenFile('goldens/gradient_button_$name.png'),
      );
    });

    testWidgets('StatusChip $name golden', (tester) async {
      await pumpThemed(
        tester,
        theme: theme,
        child: const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusChip(kind: AppStatusKind.scheduled),
            StatusChip(kind: AppStatusKind.attended),
            StatusChip(kind: AppStatusKind.emergency),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(find.byType(Wrap), matchesGoldenFile('goldens/status_chip_$name.png'));
    });

    testWidgets('SoftCard $name golden', (tester) async {
      await pumpThemed(
        tester,
        theme: theme,
        child: const SizedBox(width: 280, child: SoftCard(child: Text('بطاقة ناعمة'))),
      );
      await tester.pumpAndSettle();
      await expectLater(find.byType(SoftCard), matchesGoldenFile('goldens/soft_card_$name.png'));
    });
  }
}
