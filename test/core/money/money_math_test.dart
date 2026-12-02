import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/money/money_math.dart';

void main() {
  group('MoneyMath', () {
    test('USD identity toBase/fromBase', () {
      // 10.00 USD, rate 1.0000 → e4 = 10000
      final base = MoneyMath.toBase(amountMinor: 1000, unitsPerUsdE4: 10000, fromDecimalPlaces: 2);
      expect(base, 1000);
      expect(MoneyMath.fromBase(baseMinor: base, unitsPerUsdE4: 10000, toDecimalPlaces: 2), 1000);
    });

    test('SYP to USD and back with rounding', () {
      // 15,000 SYP per 1 USD → e4 = 15000 * 10000 = 150000000
      const rate = 150000000;
      // 15000 SYP (0 decimals) = 1 USD = 100 cents
      final base = MoneyMath.toBase(amountMinor: 15000, unitsPerUsdE4: rate, fromDecimalPlaces: 0);
      expect(base, 100);

      final back = MoneyMath.fromBase(baseMinor: base, unitsPerUsdE4: rate, toDecimalPlaces: 0);
      expect(back, 15000);
    });

    test('partial payment convert SYP → USD invoice currency', () {
      const sypRate = 150000000;
      const usdRate = 10000;
      // Pay 7500 SYP toward a USD invoice → should apply 50 cents
      final applied = MoneyMath.convert(
        amountMinor: 7500,
        fromRateE4: sypRate,
        toRateE4: usdRate,
        fromDecimalPlaces: 0,
        toDecimalPlaces: 2,
      );
      expect(applied, 50);
    });

    test('applyDiscount never negative', () {
      expect(MoneyMath.applyDiscount(subtotalMinor: 100, discountMinor: 30), 70);
      expect(MoneyMath.applyDiscount(subtotalMinor: 100, discountMinor: 150), 0);
    });

    test('rounding half-up on toBase', () {
      // 1 SYP at 15000/USD → 1/15000 USD ≈ 0.00666... cents?
      // base_minor = amount * 10000 * 100 / (rate * 1) = 1 * 1e6 / 150000000 = 0.00666 → rounds to 0
      final base = MoneyMath.toBase(amountMinor: 1, unitsPerUsdE4: 150000000, fromDecimalPlaces: 0);
      expect(base, 0);

      // 75 SYP → 75 * 1e6 / 1.5e8 = 0.5 → rounds to 1 cent
      final half = MoneyMath.toBase(
        amountMinor: 75,
        unitsPerUsdE4: 150000000,
        fromDecimalPlaces: 0,
      );
      expect(half, 1);
    });
  });
}
