import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/presentation/shell/app_shell.dart';
import 'package:template/core/presentation/shell/quick_add_sheet.dart';
import 'package:template/core/theme/app_theme.dart';

void main() {
  testWidgets('FAB opens quick add sheet', (tester) async {
    final router = GoRouter(
      initialLocation: '/today',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/today',
                  builder: (_, _) => const ColoredBox(color: Color(0xFFFFFFFF)),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/owners', builder: (_, _) => const Text('owners'))],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/inventory', builder: (_, _) => const Text('inventory'))],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/more', builder: (_, _) => const Text('more'))],
            ),
          ],
        ),
        GoRoute(
          path: '/appointments/new',
          builder: (_, _) => const Scaffold(body: Text('new-appointment')),
        ),
        GoRoute(
          path: '/pharmacy/dose-calculator',
          builder: (_, _) => const Scaffold(body: Text('dose')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(QuickAddSheet), findsOneWidget);
    expect(find.text(ArStrings.quickAdd), findsOneWidget);
    expect(find.text(ArStrings.addAppointment), findsOneWidget);

    await tester.tap(find.text(ArStrings.addAppointment));
    await tester.pumpAndSettle();

    expect(find.text('new-appointment'), findsOneWidget);
  });
}
