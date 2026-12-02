import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTheme {
  static const Color primaryColor = Color(0xff054239);
  static const Color tertiaryColor = Color.fromARGB(255, 12, 102, 105);
  static const Color secondaryColor = Color(0xffb9a779);
  static const Color errorColor = Colors.redAccent;
  static const Color surfaceColor = Color(0xffffffff);
  static const Color backgroundColor = Color(0xffedebe0);
  static const Color onPrimaryColor = Colors.white;
  static const Color onSecondaryColor = Colors.black;
  static const Color onSurfaceColor = Color(0xff161616);
  static const Color onErrorColor = Colors.white;

  static const Color darkSurface = Color(0xff1c1c1e);
  static const Color darkBackground = Color(0xff121212);
  static const Color darkOnSurface = Color(0xfff2f2f2);

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;
  static const double spacingXXXL = 32.0;

  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;

  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  static const double elevationXL = 12.0;

  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  static ThemeData get lightTheme => _buildTheme(
    brightness: Brightness.light,
    background: backgroundColor,
    surface: surfaceColor,
    onSurface: onSurfaceColor,
  );

  static ThemeData get darkTheme => _buildTheme(
    brightness: Brightness.dark,
    background: darkBackground,
    surface: darkSurface,
    onSurface: darkOnSurface,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      fontFamily: 'Cairo',
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primaryColor,
        tertiary: tertiaryColor,
        onPrimary: onPrimaryColor,
        secondary: secondaryColor,
        onSecondary: onSecondaryColor,
        error: errorColor,
        onError: onErrorColor,
        surface: surface,
        onSurface: onSurface,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        centerTitle: true,
        elevation: elevationM,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(radiusL)),
        ),
        titleTextStyle: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: onPrimaryColor,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: elevationM,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
        margin: const EdgeInsets.symmetric(horizontal: spacingL, vertical: spacingS),
        color: surface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: spacingM),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3), width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3), width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: primaryColor, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: errorColor, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: errorColor, width: 2.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          elevation: elevationM,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
          padding: const EdgeInsets.symmetric(horizontal: spacingXL, vertical: spacingM),
          textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        elevation: elevationL,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: spacingS),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusS)),
        tileColor: surface,
        selectedTileColor: primaryColor.withValues(alpha: 0.1),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey.withValues(alpha: isDark ? 0.4 : 0.3),
        thickness: 1.0,
        space: 1.0,
      ),
      iconTheme: IconThemeData(color: onSurface, size: 24.0),
      textTheme: TextTheme(
        displayLarge: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w900, color: onSurface),
        displayMedium: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w800, color: onSurface),
        displaySmall: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700, color: onSurface),
        headlineLarge: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w700, color: onSurface),
        headlineMedium: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: onSurface),
        headlineSmall: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: onSurface),
        titleLarge: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: onSurface),
        titleMedium: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: onSurface),
        titleSmall: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: onSurface),
        bodyLarge: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w400, color: onSurface),
        bodyMedium: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400, color: onSurface),
        bodySmall: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
          color: onSurface.withValues(alpha: 0.7),
        ),
        labelLarge: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: onSurface),
        labelMedium: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: onSurface),
        labelSmall: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
          color: onSurface.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  static const Curve animationCurve = Curves.easeInOutCubic;
}
