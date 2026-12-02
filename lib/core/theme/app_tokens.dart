import 'package:flutter/material.dart';

/// Semantic design tokens for the Gentle Sky theme (light/dark).
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.primary,
    required this.primaryLight,
    required this.cyan,
    required this.deep,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.outline,
    required this.text,
    required this.textSecondary,
    required this.warm,
    required this.success,
    required this.warning,
    required this.error,
    required this.errorSoft,
    required this.onPrimary,
    required this.heroGradient,
    required this.primaryGradient,
    required this.softBgGradient,
    required this.warmGradient,
    required this.radiusCard,
    required this.radiusField,
    required this.radiusSheet,
    required this.radiusPill,
    required this.radiusS,
    required this.softShadow,
    required this.spacingXS,
    required this.spacingS,
    required this.spacingM,
    required this.spacingL,
    required this.spacingXL,
    required this.spacingXXL,
    required this.spacingXXXL,
    required this.durationFast,
    required this.durationNormal,
    required this.durationSlow,
    required this.curveStandard,
    required this.curvePress,
  });

  // —— Colors ——
  final Color primary;
  final Color primaryLight;
  final Color cyan;
  final Color deep;
  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color outline;
  final Color text;
  final Color textSecondary;
  final Color warm;
  final Color success;
  final Color warning;
  final Color error;
  final Color errorSoft;
  final Color onPrimary;

  // —— Gradients (Directional) ——
  final LinearGradient heroGradient;
  final LinearGradient primaryGradient;
  final LinearGradient softBgGradient;
  final LinearGradient warmGradient;

  // —— Radii ——
  final double radiusCard;
  final double radiusField;
  final double radiusSheet;
  final double radiusPill;
  final double radiusS;

  // —— Shadows ——
  final List<BoxShadow> softShadow;

  // —— Spacing ——
  final double spacingXS;
  final double spacingS;
  final double spacingM;
  final double spacingL;
  final double spacingXL;
  final double spacingXXL;
  final double spacingXXXL;

  // —— Motion ——
  final Duration durationFast;
  final Duration durationNormal;
  final Duration durationSlow;
  final Curve curveStandard;
  final Curve curvePress;

  static const _spacingXS = 4.0;
  static const _spacingS = 8.0;
  static const _spacingM = 12.0;
  static const _spacingL = 16.0;
  static const _spacingXL = 20.0;
  static const _spacingXXL = 24.0;
  static const _spacingXXXL = 32.0;

  static const _radiusCard = 20.0;
  static const _radiusField = 16.0;
  static const _radiusSheet = 28.0;
  static const _radiusPill = 999.0;
  static const _radiusS = 8.0;

  static const _durationFast = Duration(milliseconds: 200);
  static const _durationNormal = Duration(milliseconds: 300);
  static const _durationSlow = Duration(milliseconds: 500);

  /// Shared spacing/radius/motion values (source of truth for [AppTheme] aliases).
  static const double spacingXSValue = _spacingXS;
  static const double spacingSValue = _spacingS;
  static const double spacingMValue = _spacingM;
  static const double spacingLValue = _spacingL;
  static const double spacingXLValue = _spacingXL;
  static const double spacingXXLValue = _spacingXXL;
  static const double spacingXXXLValue = _spacingXXXL;
  static const double radiusCardValue = _radiusCard;
  static const double radiusFieldValue = _radiusField;
  static const double radiusSheetValue = _radiusSheet;
  static const double radiusPillValue = _radiusPill;
  static const double radiusSValue = _radiusS;
  static const Duration durationFastValue = _durationFast;
  static const Duration durationNormalValue = _durationNormal;
  static const Duration durationSlowValue = _durationSlow;

  static const light = AppTokens(
    primary: Color(0xFF0284C7),
    primaryLight: Color(0xFF38BDF8),
    cyan: Color(0xFF22D3EE),
    deep: Color(0xFF0369A1),
    background: Color(0xFFF0F9FF),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFE0F2FE),
    outline: Color(0xFFBAE6FD),
    text: Color(0xFF0F2A3D),
    textSecondary: Color(0xFF5B7083),
    warm: Color(0xFFFF9E7A),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFEF4444),
    errorSoft: Color(0xFFFCA5A5),
    onPrimary: Color(0xFFFFFFFF),
    heroGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFF0EA5E9), Color(0xFF22D3EE)],
    ),
    primaryGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFF0369A1), Color(0xFF0284C7)],
    ),
    softBgGradient: LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF), Color(0xFFFFFFFF)],
    ),
    warmGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFFFFB88C), Color(0xFFFF9E7A)],
    ),
    radiusCard: _radiusCard,
    radiusField: _radiusField,
    radiusSheet: _radiusSheet,
    radiusPill: _radiusPill,
    radiusS: _radiusS,
    softShadow: [BoxShadow(color: Color(0x1F0284C7), blurRadius: 16, offset: Offset(0, 6))],
    spacingXS: _spacingXS,
    spacingS: _spacingS,
    spacingM: _spacingM,
    spacingL: _spacingL,
    spacingXL: _spacingXL,
    spacingXXL: _spacingXXL,
    spacingXXXL: _spacingXXXL,
    durationFast: _durationFast,
    durationNormal: _durationNormal,
    durationSlow: _durationSlow,
    curveStandard: Curves.easeInOutCubic,
    curvePress: Curves.easeOutCubic,
  );

  static const dark = AppTokens(
    primary: Color(0xFF38BDF8),
    primaryLight: Color(0xFF7DD3FC),
    cyan: Color(0xFF67E8F9),
    deep: Color(0xFF0C4A6E),
    background: Color(0xFF08141D),
    surface: Color(0xFF0F2433),
    surfaceHigh: Color(0xFF163247),
    outline: Color(0xFF1E4A66),
    text: Color(0xFFE6F4FB),
    textSecondary: Color(0xFF9DB6C7),
    warm: Color(0xFFFFB59A),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    errorSoft: Color(0xFFFCA5A5),
    onPrimary: Color(0xFF0F2A3D),
    heroGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFF0EA5E9), Color(0xFF22D3EE)],
    ),
    primaryGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFF0C4A6E), Color(0xFF0284C7)],
    ),
    softBgGradient: LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [Color(0xFF163247), Color(0xFF0F2433), Color(0xFF08141D)],
    ),
    warmGradient: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [Color(0xFFFFB88C), Color(0xFFFF9E7A)],
    ),
    radiusCard: _radiusCard,
    radiusField: _radiusField,
    radiusSheet: _radiusSheet,
    radiusPill: _radiusPill,
    radiusS: _radiusS,
    softShadow: [BoxShadow(color: Color(0x4038BDF8), blurRadius: 16, offset: Offset(0, 6))],
    spacingXS: _spacingXS,
    spacingS: _spacingS,
    spacingM: _spacingM,
    spacingL: _spacingL,
    spacingXL: _spacingXL,
    spacingXXL: _spacingXXL,
    spacingXXXL: _spacingXXXL,
    durationFast: _durationFast,
    durationNormal: _durationNormal,
    durationSlow: _durationSlow,
    curveStandard: Curves.easeInOutCubic,
    curvePress: Curves.easeOutCubic,
  );

  @override
  AppTokens copyWith({
    Color? primary,
    Color? primaryLight,
    Color? cyan,
    Color? deep,
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? outline,
    Color? text,
    Color? textSecondary,
    Color? warm,
    Color? success,
    Color? warning,
    Color? error,
    Color? errorSoft,
    Color? onPrimary,
    LinearGradient? heroGradient,
    LinearGradient? primaryGradient,
    LinearGradient? softBgGradient,
    LinearGradient? warmGradient,
    double? radiusCard,
    double? radiusField,
    double? radiusSheet,
    double? radiusPill,
    double? radiusS,
    List<BoxShadow>? softShadow,
    double? spacingXS,
    double? spacingS,
    double? spacingM,
    double? spacingL,
    double? spacingXL,
    double? spacingXXL,
    double? spacingXXXL,
    Duration? durationFast,
    Duration? durationNormal,
    Duration? durationSlow,
    Curve? curveStandard,
    Curve? curvePress,
  }) {
    return AppTokens(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      cyan: cyan ?? this.cyan,
      deep: deep ?? this.deep,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      outline: outline ?? this.outline,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      warm: warm ?? this.warm,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      onPrimary: onPrimary ?? this.onPrimary,
      heroGradient: heroGradient ?? this.heroGradient,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      softBgGradient: softBgGradient ?? this.softBgGradient,
      warmGradient: warmGradient ?? this.warmGradient,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusField: radiusField ?? this.radiusField,
      radiusSheet: radiusSheet ?? this.radiusSheet,
      radiusPill: radiusPill ?? this.radiusPill,
      radiusS: radiusS ?? this.radiusS,
      softShadow: softShadow ?? this.softShadow,
      spacingXS: spacingXS ?? this.spacingXS,
      spacingS: spacingS ?? this.spacingS,
      spacingM: spacingM ?? this.spacingM,
      spacingL: spacingL ?? this.spacingL,
      spacingXL: spacingXL ?? this.spacingXL,
      spacingXXL: spacingXXL ?? this.spacingXXL,
      spacingXXXL: spacingXXXL ?? this.spacingXXXL,
      durationFast: durationFast ?? this.durationFast,
      durationNormal: durationNormal ?? this.durationNormal,
      durationSlow: durationSlow ?? this.durationSlow,
      curveStandard: curveStandard ?? this.curveStandard,
      curvePress: curvePress ?? this.curvePress,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      primary: c(primary, other.primary),
      primaryLight: c(primaryLight, other.primaryLight),
      cyan: c(cyan, other.cyan),
      deep: c(deep, other.deep),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceHigh: c(surfaceHigh, other.surfaceHigh),
      outline: c(outline, other.outline),
      text: c(text, other.text),
      textSecondary: c(textSecondary, other.textSecondary),
      warm: c(warm, other.warm),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      error: c(error, other.error),
      errorSoft: c(errorSoft, other.errorSoft),
      onPrimary: c(onPrimary, other.onPrimary),
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      primaryGradient: LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      softBgGradient: LinearGradient.lerp(softBgGradient, other.softBgGradient, t)!,
      warmGradient: LinearGradient.lerp(warmGradient, other.warmGradient, t)!,
      radiusCard: t < 0.5 ? radiusCard : other.radiusCard,
      radiusField: t < 0.5 ? radiusField : other.radiusField,
      radiusSheet: t < 0.5 ? radiusSheet : other.radiusSheet,
      radiusPill: t < 0.5 ? radiusPill : other.radiusPill,
      radiusS: t < 0.5 ? radiusS : other.radiusS,
      softShadow: t < 0.5 ? softShadow : other.softShadow,
      spacingXS: t < 0.5 ? spacingXS : other.spacingXS,
      spacingS: t < 0.5 ? spacingS : other.spacingS,
      spacingM: t < 0.5 ? spacingM : other.spacingM,
      spacingL: t < 0.5 ? spacingL : other.spacingL,
      spacingXL: t < 0.5 ? spacingXL : other.spacingXL,
      spacingXXL: t < 0.5 ? spacingXXL : other.spacingXXL,
      spacingXXXL: t < 0.5 ? spacingXXXL : other.spacingXXXL,
      durationFast: t < 0.5 ? durationFast : other.durationFast,
      durationNormal: t < 0.5 ? durationNormal : other.durationNormal,
      durationSlow: t < 0.5 ? durationSlow : other.durationSlow,
      curveStandard: t < 0.5 ? curveStandard : other.curveStandard,
      curvePress: t < 0.5 ? curvePress : other.curvePress,
    );
  }
}

extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
