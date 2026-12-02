/// Pure helpers for patient age display and approximate birth-date entry.
abstract final class PatientAge {
  /// Human-readable age from [birthDate] relative to [now] (local calendar).
  static String formatAge(DateTime birthDate, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final b = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final today = DateTime(n.year, n.month, n.day);
    if (b.isAfter(today)) return '—';

    var years = today.year - b.year;
    var months = today.month - b.month;
    if (today.day < b.day) months -= 1;
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years < 0) return '—';
    return _format(years, months);
  }

  /// Approximate birth date from whole [years] and [months] before [now].
  static DateTime approximateBirthDate({required int years, required int months, DateTime? now}) {
    final n = now ?? DateTime.now();
    final totalMonths = (years.clamp(0, 100) * 12) + months.clamp(0, 11);
    final anchor = DateTime(n.year, n.month, n.day);
    final y = anchor.year - (totalMonths ~/ 12);
    final m = anchor.month - (totalMonths % 12);
    if (m <= 0) {
      return DateTime(y - 1, m + 12, 1);
    }
    return DateTime(y, m, 1);
  }

  static ({int years, int months}) breakdown(DateTime birthDate, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final b = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final today = DateTime(n.year, n.month, n.day);
    if (b.isAfter(today)) return (years: 0, months: 0);
    var years = today.year - b.year;
    var months = today.month - b.month;
    if (today.day < b.day) months -= 1;
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years < 0) return (years: 0, months: 0);
    return (years: years, months: months);
  }

  static String _format(int years, int months) {
    if (years <= 0 && months <= 0) return '—';
    if (years <= 0) return '$months شهر';
    if (months <= 0) return '$years سنة';
    return '$years سنة و $months شهر';
  }
}
