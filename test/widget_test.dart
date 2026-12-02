import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/money/money_math.dart';

void main() {
  test('MoneyMath smoke for test runner wiring', () {
    expect(MoneyMath.applyDiscount(subtotalMinor: 10, discountMinor: 3), 7);
  });
}
