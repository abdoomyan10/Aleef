import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../cubit/today_appointments_cubit.dart';

class WeekDayStrip extends StatelessWidget {
  const WeekDayStrip({
    super.key,
    required this.selectedDay,
    required this.appointmentDays,
    required this.onSelectDay,
    required this.onJumpToToday,
  });

  final DateTime selectedDay;
  final Set<DateTime> appointmentDays;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onJumpToToday;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final start = TodayAppointmentsCubit.weekStart(selectedDay);
    final today = TodayAppointmentsCubit.dateOnly(DateTime.now());
    final dayFmt = DateFormat('E', 'ar');
    final isTodaySelected = TodayAppointmentsCubit.dateOnly(selectedDay) == today;

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) SizedBox(width: tokens.spacingXS),
                Expanded(
                  child: _DayCell(
                    day: start.add(Duration(days: i)),
                    label: dayFmt.format(start.add(Duration(days: i))),
                    selected:
                        TodayAppointmentsCubit.dateOnly(selectedDay) ==
                        start.add(Duration(days: i)),
                    hasAppointments: appointmentDays.contains(start.add(Duration(days: i))),
                    isToday: today == start.add(Duration(days: i)),
                    onTap: () => onSelectDay(start.add(Duration(days: i))),
                  ),
                ),
              ],
            ],
          ),
          if (!isTodaySelected) ...[
            SizedBox(height: tokens.spacingS),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: onJumpToToday, child: const Text(ArStrings.jumpToToday)),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.label,
    required this.selected,
    required this.hasAppointments,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final String label;
  final bool selected;
  final bool hasAppointments;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bg = selected ? tokens.primary : (isToday ? tokens.surfaceHigh : null);
    final fg = selected ? tokens.onPrimary : tokens.text;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(tokens.radiusField),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusField),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.spacingS),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? tokens.onPrimary.withValues(alpha: 0.85) : tokens.textSecondary,
                ),
              ),
              SizedBox(height: tokens.spacingXS),
              Text(
                '${day.day}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: selected || isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              SizedBox(height: tokens.spacingXS),
              SizedBox(
                width: 6,
                height: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasAppointments ? (selected ? tokens.onPrimary : tokens.primary) : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
