/// Sole place for monetary arithmetic. All amounts are integer minor units.
///
/// Exchange rates use `units_per_usd_e4`: how many units of a currency equal
/// 1 USD, multiplied by 10⁴.
///
/// Conversion to base (USD): `base = amount / units_per_usd`, adjusted for
/// each currency's [decimalPlaces].
abstract final class MoneyMath {
  static const int rateScale = 10000;
  static const int baseDecimalPlaces = 2;

  /// Converts [amountMinor] from a currency into USD minor units.
  static int toBase({
    required int amountMinor,
    required int unitsPerUsdE4,
    required int fromDecimalPlaces,
  }) {
    _ensurePositiveRate(unitsPerUsdE4);
    // amount_major = amountMinor / 10^fromDecimals
    // usd_major = amount_major / (unitsPerUsdE4 / 10000)
    //           = amountMinor * 10000 / (unitsPerUsdE4 * 10^fromDecimals)
    // usd_minor = usd_major * 100
    final fromScale = _pow10(fromDecimalPlaces);
    final baseScale = _pow10(baseDecimalPlaces);
    final numerator = BigInt.from(amountMinor) * BigInt.from(rateScale) * BigInt.from(baseScale);
    final denominator = BigInt.from(unitsPerUsdE4) * BigInt.from(fromScale);
    return _divRound(numerator, denominator);
  }

  /// Converts USD minor units into another currency's minor units.
  static int fromBase({
    required int baseMinor,
    required int unitsPerUsdE4,
    required int toDecimalPlaces,
  }) {
    _ensurePositiveRate(unitsPerUsdE4);
    final toScale = _pow10(toDecimalPlaces);
    final baseScale = _pow10(baseDecimalPlaces);
    final numerator = BigInt.from(baseMinor) * BigInt.from(unitsPerUsdE4) * BigInt.from(toScale);
    final denominator = BigInt.from(rateScale) * BigInt.from(baseScale);
    return _divRound(numerator, denominator);
  }

  /// Converts [amountMinor] from one rate to another (both vs USD).
  static int convert({
    required int amountMinor,
    required int fromRateE4,
    required int toRateE4,
    required int fromDecimalPlaces,
    required int toDecimalPlaces,
  }) {
    final base = toBase(
      amountMinor: amountMinor,
      unitsPerUsdE4: fromRateE4,
      fromDecimalPlaces: fromDecimalPlaces,
    );
    return fromBase(baseMinor: base, unitsPerUsdE4: toRateE4, toDecimalPlaces: toDecimalPlaces);
  }

  /// Applies a fixed discount in the same currency. Result never goes below 0.
  static int applyDiscount({required int subtotalMinor, required int discountMinor}) {
    final result = subtotalMinor - discountMinor;
    return result < 0 ? 0 : result;
  }

  /// Half-up rounding to [decimalPlaces] when scaling a major-unit integer.
  /// [majorUnits] is already in whole currency units (no fraction).
  static int toMinor(int majorUnits, int decimalPlaces) {
    return majorUnits * _pow10(decimalPlaces);
  }

  static int fromMinorTrunc(int minorUnits, int decimalPlaces) {
    return minorUnits ~/ _pow10(decimalPlaces);
  }

  static void _ensurePositiveRate(int rateE4) {
    if (rateE4 <= 0) {
      throw ArgumentError.value(rateE4, 'unitsPerUsdE4', 'must be > 0');
    }
  }

  static int _pow10(int exp) {
    var r = 1;
    for (var i = 0; i < exp; i++) {
      r *= 10;
    }
    return r;
  }

  /// Integer division with half-up rounding away from zero for negatives.
  static int _divRound(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) {
      throw ArgumentError('division by zero');
    }
    final negative = (numerator.isNegative) ^ (denominator.isNegative);
    final numAbs = numerator.abs();
    final denAbs = denominator.abs();
    final q = numAbs ~/ denAbs;
    final rem = numAbs % denAbs;
    final rounded = (rem * BigInt.two >= denAbs) ? q + BigInt.one : q;
    final asInt = rounded.toInt();
    return negative ? -asInt : asInt;
  }
}
