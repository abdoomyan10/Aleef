import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/patients/domain/patient_age.dart';

void main() {
  final now = DateTime(2024, 6, 15);

  test('formatAge years and months', () {
    expect(PatientAge.formatAge(DateTime(2021, 6, 15), now: now), '3 سنة');
    expect(PatientAge.formatAge(DateTime(2022, 3, 15), now: now), '2 سنة و 3 شهر');
    expect(PatientAge.formatAge(DateTime(2024, 3, 15), now: now), '3 شهر');
  });

  test('approximateBirthDate subtracts years and months', () {
    final birth = PatientAge.approximateBirthDate(years: 2, months: 3, now: now);
    expect(birth, DateTime(2022, 3, 1));
  });

  test('approximateBirthDate clamps months into prior year', () {
    final birth = PatientAge.approximateBirthDate(years: 0, months: 14, now: now);
    // months clamped to 11 → 2024-06 minus 11 months = 2023-07-01
    expect(birth, DateTime(2023, 7, 1));
  });
}
