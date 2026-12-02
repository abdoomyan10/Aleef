import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/domain/quantity.dart';

void main() {
  group('Quantity', () {
    test('parse and format round-trip', () {
      expect(Quantity.parse('1.5').scaled, 150);
      expect(Quantity.parse('1,5').format(), '1.50');
      expect(Quantity.parse('-2').scaled, -200);
      expect(const Quantity(250).format(), '2.50');
    });

    test('arithmetic', () {
      final a = Quantity.parse('1.25');
      final b = Quantity.parse('0.75');
      expect((a + b).scaled, 200);
      expect((a - b).scaled, 50);
      expect((-a).scaled, -125);
    });
  });
}
