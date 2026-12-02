import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/pharmacy/domain/dose_calculator.dart';

void main() {
  group('DoseCalculator.volumeMl', () {
    test('tiny weight', () {
      // 0.5 kg * 10 mg/kg / 100 mg/ml = 0.05 ml → scaled 5
      final q = DoseCalculator.volumeMl(weightKg: 0.5, doseMgPerKg: 10, concentrationMgPerMl: 100);
      expect(q.scaled, 5);
      expect(q.format(), '0.05');
    });

    test('600 kg equine', () {
      // 600 * 2.2 / 100 = 13.2 ml → 1320
      final q = DoseCalculator.volumeMl(weightKg: 600, doseMgPerKg: 2.2, concentrationMgPerMl: 100);
      expect(q, const Quantity(1320));
    });

    test('high concentration yields small volume', () {
      // 10 * 5 / 500 = 0.1 ml → 10
      final q = DoseCalculator.volumeMl(weightKg: 10, doseMgPerKg: 5, concentrationMgPerMl: 500);
      expect(q.scaled, 10);
    });

    test('half-up rounding to hundredths', () {
      // 3 * 1 / 7 ≈ 0.42857… → 0.43 ml → 43
      final q = DoseCalculator.volumeMl(weightKg: 3, doseMgPerKg: 1, concentrationMgPerMl: 7);
      expect(q.scaled, 43);
    });

    test('rejects weight above 1000 kg', () {
      expect(
        () => DoseCalculator.volumeMl(weightKg: 1000.1, doseMgPerKg: 1, concentrationMgPerMl: 1),
        throwsArgumentError,
      );
    });

    test('allows 1000 kg', () {
      final q = DoseCalculator.volumeMl(weightKg: 1000, doseMgPerKg: 1, concentrationMgPerMl: 100);
      expect(q.scaled, 1000); // 10.00 ml
    });
  });
}
