import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/features/debug/presentation/pages/theme_gallery_screen.dart';

import '../../helpers/load_fonts.dart';

/// Captures ThemeGallery light/dark frames into docs/theme/ for design review.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadCairoFonts);

  Future<void> pumpGallery(WidgetTester tester, {required ThemeData theme}) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('ar'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
        home: const ThemeGalleryScreen(),
      ),
    );
    await tester.pump();
  }

  testWidgets('write gallery light screenshot', (tester) async {
    await pumpGallery(tester, theme: AppTheme.lightTheme);
    await expectLater(
      find.byType(ThemeGalleryScreen),
      matchesGoldenFile('../../../docs/theme/gallery_light.png'),
    );
  });

  testWidgets('write gallery dark screenshot', (tester) async {
    await pumpGallery(tester, theme: AppTheme.darkTheme);
    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pump();
    await expectLater(
      find.byType(ThemeGalleryScreen),
      matchesGoldenFile('../../../docs/theme/gallery_dark.png'),
    );
  });
}
