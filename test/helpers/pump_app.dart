import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/theme/app_theme.dart';

/// Pumps [home] under ScreenUtil + RTL Arabic MaterialApp (T7).
Future<void> pumpApp(WidgetTester tester, Widget home) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          locale: const Locale('ar'),
          theme: AppTheme.lightTheme,
          builder: (context, nested) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: nested ?? const SizedBox.shrink(),
            );
          },
          home: child,
        );
      },
      child: home,
    ),
  );
}
