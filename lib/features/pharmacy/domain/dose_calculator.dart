import '../../../core/domain/quantity.dart';

/// Pure dose helpers. Output volume is [Quantity] scaled ×100 (ml).
///
/// Disclaimer for UI: assistant reference only — clinical decision rests with the veterinarian.
abstract final class DoseCalculator {
  static const double maxWeightKg = 1000;

  /// `ml = weightKg * doseMgPerKg / concentrationMgPerMl`, half-up to hundredths.
  static Quantity volumeMl({
    required double weightKg,
    required double doseMgPerKg,
    required double concentrationMgPerMl,
  }) {
    if (weightKg <= 0) {
      throw ArgumentError.value(weightKg, 'weightKg', 'must be > 0');
    }
    if (weightKg > maxWeightKg) {
      throw ArgumentError.value(weightKg, 'weightKg', 'must be ≤ $maxWeightKg');
    }
    if (doseMgPerKg <= 0) {
      throw ArgumentError.value(doseMgPerKg, 'doseMgPerKg', 'must be > 0');
    }
    if (concentrationMgPerMl <= 0) {
      throw ArgumentError.value(concentrationMgPerMl, 'concentrationMgPerMl', 'must be > 0');
    }

    final ml = weightKg * doseMgPerKg / concentrationMgPerMl;
    final scaled = _roundHalfUp(ml * Quantity.scale);
    return Quantity(scaled);
  }

  /// Half-up away from zero for positives (dose volumes are non-negative).
  static int _roundHalfUp(double value) {
    if (value.isNaN || value.isInfinite) {
      throw ArgumentError.value(value, 'value', 'must be finite');
    }
    return (value + 0.5).floor();
  }
}
