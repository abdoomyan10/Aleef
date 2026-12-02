import 'package:equatable/equatable.dart';

/// Domain value object for quantities stored as integers scaled by ×100.
/// Example: 1.5 units → [scaled] = 150.
class Quantity extends Equatable implements Comparable<Quantity> {
  const Quantity(this.scaled);

  /// Integer minor units (×100).
  final int scaled;

  static const int scale = 100;
  static const Quantity zero = Quantity(0);
  static const Quantity one = Quantity(scale);

  factory Quantity.fromWhole(int whole, [int hundredths = 0]) {
    if (hundredths < 0 || hundredths >= scale) {
      throw ArgumentError.value(hundredths, 'hundredths', 'must be 0..99');
    }
    final sign = whole < 0 ? -1 : 1;
    return Quantity(sign * (whole.abs() * scale + hundredths));
  }

  /// Parses strings like `1`, `1.5`, `1,50`.
  factory Quantity.parse(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      throw FormatException('empty quantity', raw);
    }
    final negative = normalized.startsWith('-');
    final body = negative ? normalized.substring(1) : normalized;
    final parts = body.split('.');
    if (parts.length > 2) {
      throw FormatException('invalid quantity', raw);
    }
    final whole = int.parse(parts[0].isEmpty ? '0' : parts[0]);
    final frac = parts.length > 1 ? parts[1].padRight(2, '0').substring(0, 2) : '00';
    if (frac.length != 2 || int.tryParse(frac) == null) {
      throw FormatException('invalid fraction', raw);
    }
    final scaled = whole * scale + int.parse(frac);
    return Quantity(negative ? -scaled : scaled);
  }

  factory Quantity.tryParse(String raw, {Quantity fallback = zero}) {
    try {
      return Quantity.parse(raw);
    } catch (_) {
      return fallback;
    }
  }

  int get whole => scaled ~/ scale;
  int get hundredths => scaled.abs() % scale;

  Quantity operator +(Quantity other) => Quantity(scaled + other.scaled);
  Quantity operator -(Quantity other) => Quantity(scaled - other.scaled);
  Quantity operator -() => Quantity(-scaled);

  bool operator >(Quantity other) => scaled > other.scaled;
  bool operator <(Quantity other) => scaled < other.scaled;
  bool operator >=(Quantity other) => scaled >= other.scaled;
  bool operator <=(Quantity other) => scaled <= other.scaled;

  Quantity min(Quantity other) => this <= other ? this : other;
  Quantity abs() => Quantity(scaled.abs());

  String format() {
    final sign = scaled < 0 ? '-' : '';
    final abs = scaled.abs();
    final w = abs ~/ scale;
    final f = abs % scale;
    if (f == 0) return '$sign$w';
    return '$sign$w.${f.toString().padLeft(2, '0')}';
  }

  @override
  int compareTo(Quantity other) => scaled.compareTo(other.scaled);

  @override
  List<Object?> get props => [scaled];

  @override
  String toString() => 'Quantity(${format()})';
}
