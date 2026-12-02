import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Gentle Sky Material 3 theme. Spacing/radius aliases proxy [AppTokens] values.
class AppTheme {
  AppTheme._();

  // Proxies — source of truth is [AppTokens].
  static const double spacingXS = AppTokens.spacingXSValue;
  static const double spacingS = AppTokens.spacingSValue;
  static const double spacingM = AppTokens.spacingMValue;
  static const double spacingL = AppTokens.spacingLValue;
  static const double spacingXL = AppTokens.spacingXLValue;
  static const double spacingXXL = AppTokens.spacingXXLValue;
  static const double spacingXXXL = AppTokens.spacingXXXLValue;

  static const double radiusS = AppTokens.radiusSValue;
  static const double radiusM = 12.0;
  static const double radiusL = AppTokens.radiusFieldValue;
  static const double radiusXL = AppTokens.radiusCardValue;
  static const double radiusXXL = 24.0;
  static const double radiusPill = AppTokens.radiusPillValue;
  static const double radiusSheet = AppTokens.radiusSheetValue;

  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  static const double elevationXL = 12.0;

  static const Duration animationFast = AppTokens.durationFastValue;
  static const Duration animationNormal = AppTokens.durationNormalValue;
  static const Duration animationSlow = AppTokens.durationSlowValue;
  static const Curve animationCurve = Curves.easeInOutCubic;

  /// Legacy color accessors (prefer [BuildContext.tokens] / ColorScheme).
  static Color get primaryColor => AppTokens.light.primary;
  static Color get errorColor => AppTokens.light.error;
  static Color get surfaceColor => AppTokens.light.surface;
  static Color get backgroundColor => AppTokens.light.background;
  static Color get onPrimaryColor => AppTokens.light.onPrimary;

  static ThemeData get lightTheme => _build(AppTokens.light, Brightness.light);

  static ThemeData get darkTheme => _build(AppTokens.dark, Brightness.dark);

  static ThemeData _build(AppTokens tokens, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      primaryContainer: tokens.surfaceHigh,
      onPrimaryContainer: tokens.text,
      secondary: tokens.cyan,
      onSecondary: tokens.onPrimary,
      secondaryContainer: tokens.surfaceHigh,
      onSecondaryContainer: tokens.text,
      tertiary: tokens.warm,
      onTertiary: tokens.text,
      tertiaryContainer: tokens.surfaceHigh,
      onTertiaryContainer: tokens.text,
      error: tokens.error,
      onError: tokens.onPrimary,
      errorContainer: tokens.errorSoft.withValues(alpha: 0.35),
      onErrorContainer: tokens.text,
      surface: tokens.surface,
      onSurface: tokens.text,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.outline,
      outlineVariant: tokens.outline.withValues(alpha: 0.6),
      shadow: tokens.deep.withValues(alpha: 0.2),
      scrim: tokens.deep.withValues(alpha: 0.4),
      inverseSurface: tokens.deep,
      onInverseSurface: tokens.onPrimary,
      inversePrimary: tokens.primaryLight,
      surfaceTint: tokens.primary,
    );

    final textTheme = _textTheme(tokens);

    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radiusPill),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(tokens.radiusField),
      borderSide: BorderSide(color: tokens.outline),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: tokens.onPrimary,
        displayColor: tokens.onPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.deep,
        foregroundColor: tokens.onPrimary,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.headlineLarge?.copyWith(color: tokens.onPrimary),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.symmetric(horizontal: tokens.spacingL, vertical: tokens.spacingS),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusCard)),
        shadowColor: tokens.primary.withValues(alpha: 0.12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          minimumSize: const Size(64, 52),
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: tokens.spacingXL, vertical: tokens.spacingM),
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          minimumSize: const Size(64, 52),
          padding: EdgeInsets.symmetric(horizontal: tokens.spacingXL, vertical: tokens.spacingM),
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.primary,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: tokens.outline),
          padding: EdgeInsets.symmetric(horizontal: tokens.spacingXL, vertical: tokens.spacingM),
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacingL,
          vertical: tokens.spacingM,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusField),
          borderSide: BorderSide(color: tokens.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusField),
          borderSide: BorderSide(color: tokens.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusField),
          borderSide: BorderSide(color: tokens.error, width: 2),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceHigh,
        selectedColor: tokens.primary.withValues(alpha: 0.2),
        disabledColor: tokens.surfaceHigh.withValues(alpha: 0.5),
        labelStyle: textTheme.bodySmall!,
        secondaryLabelStyle: textTheme.bodySmall!,
        padding: EdgeInsets.symmetric(horizontal: tokens.spacingS, vertical: tokens.spacingXS),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusPill)),
        side: BorderSide(color: tokens.outline),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        modalBackgroundColor: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(tokens.radiusSheet)),
        ),
        showDragHandle: true,
        dragHandleColor: tokens.outline,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.surfaceHigh,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.bodySmall?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? tokens.primary : tokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? tokens.primary : tokens.textSecondary, size: 24);
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusCard)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.deep,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusField)),
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusCard)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.onPrimary;
          return tokens.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.primary;
          return tokens.outline;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.primary;
          return tokens.surface;
        }),
        checkColor: WidgetStatePropertyAll(tokens.onPrimary),
        side: BorderSide(color: tokens.outline, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusS)),
      ),
      dividerTheme: DividerThemeData(color: tokens.outline, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.primary,
        linearTrackColor: tokens.surfaceHigh,
        circularTrackColor: tokens.surfaceHigh,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacingL,
          vertical: tokens.spacingS,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens.radiusS)),
        iconColor: tokens.textSecondary,
        textColor: tokens.text,
      ),
      iconTheme: IconThemeData(color: tokens.text, size: 24),
      dividerColor: tokens.outline,
    );
  }

  static TextTheme _textTheme(AppTokens tokens) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: tokens.text,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: tokens.text,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: tokens.text,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: tokens.textSecondary,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: tokens.text,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: tokens.text,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: tokens.textSecondary,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: tokens.text,
        height: 1.3,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: tokens.textSecondary,
        height: 1.3,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: tokens.textSecondary,
        height: 1.3,
      ),
      displayLarge: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: tokens.text,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: tokens.text,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: tokens.text,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: tokens.text,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: tokens.text,
      ),
    );
  }
}
