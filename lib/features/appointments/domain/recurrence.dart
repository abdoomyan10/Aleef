import 'dart:convert';

/// Parsed recurrence rule stored as JSON on appointments.
///
/// Format: `{"freq":"weekly"|"every_n_days","interval":N,"until":"ISO8601"}`
class RecurrenceRule {
  const RecurrenceRule({required this.freq, required this.interval, required this.until});

  final RecurrenceFreq freq;
  final int interval;
  final DateTime until;

  static RecurrenceRule parse(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    final freqRaw = map['freq'] as String?;
    final interval = map['interval'] as int? ?? 1;
    final untilRaw = map['until'] as String?;
    if (freqRaw == null || untilRaw == null) {
      throw const FormatException('recurrence_rule missing freq/until');
    }
    final freq = RecurrenceFreq.fromJson(freqRaw);
    if (interval < 1) {
      throw const FormatException('recurrence_rule interval must be >= 1');
    }
    return RecurrenceRule(freq: freq, interval: interval, until: DateTime.parse(untilRaw));
  }

  String toJsonString() =>
      jsonEncode({'freq': freq.toJson(), 'interval': interval, 'until': until.toIso8601String()});
}

enum RecurrenceFreq {
  weekly,
  everyNDays;

  static RecurrenceFreq fromJson(String value) => switch (value) {
    'weekly' => RecurrenceFreq.weekly,
    'every_n_days' => RecurrenceFreq.everyNDays,
    _ => throw FormatException('Unknown recurrence freq: $value'),
  };

  String toJson() => switch (this) {
    RecurrenceFreq.weekly => 'weekly',
    RecurrenceFreq.everyNDays => 'every_n_days',
  };
}

/// Returns start times for materialised occurrences, including [start].
///
/// Horizon is capped at 90 days from [start]; [RecurrenceRule.until] is inclusive.
List<DateTime> generateRecurrenceStarts({
  required DateTime start,
  required RecurrenceRule rule,
  Duration horizon = const Duration(days: 90),
}) {
  final horizonEnd = start.add(horizon);
  // Inclusive until: allow any occurrence on the until calendar day.
  final untilEndOfDay = DateTime(
    rule.until.year,
    rule.until.month,
    rule.until.day,
    23,
    59,
    59,
    999,
  );
  final until = untilEndOfDay.isBefore(horizonEnd) ? untilEndOfDay : horizonEnd;
  final starts = <DateTime>[start];
  var current = start;
  while (true) {
    final next = switch (rule.freq) {
      RecurrenceFreq.weekly => current.add(Duration(days: 7 * rule.interval)),
      RecurrenceFreq.everyNDays => current.add(Duration(days: rule.interval)),
    };
    if (next.isAfter(until) || next.isAfter(horizonEnd)) break;
    starts.add(next);
    current = next;
  }
  return starts;
}
