import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../cubit/today_appointments_cubit.dart';
import 'timeline_appointment_tile.dart';

class AppointmentTimeline extends StatelessWidget {
  const AppointmentTimeline({
    super.key,
    required this.items,
    required this.now,
    this.onTap,
    this.onAttend,
    this.onCancel,
    this.onNoShow,
  });

  final List<DayAppointmentVm> items;
  final DateTime now;
  final ValueChanged<DayAppointmentVm>? onTap;
  final ValueChanged<DayAppointmentVm>? onAttend;
  final ValueChanged<DayAppointmentVm>? onCancel;
  final ValueChanged<DayAppointmentVm>? onNoShow;

  static const _gapThreshold = Duration(minutes: 30);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final children = <Widget>[];

    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        final prev = items[i - 1].appointment;
        final curr = items[i].appointment;
        final prevEnd = prev.endAt ?? prev.startAt;
        final gap = curr.startAt.difference(prevEnd);
        if (gap >= _gapThreshold) {
          children.add(
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 48 + 12 + tokens.spacingM,
                bottom: tokens.spacingM,
              ),
              child: Text(
                ArStrings.gapMinutes(gap.inMinutes),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
              ),
            ),
          );
        }
      }

      final item = items[i];
      children.add(
        TimelineAppointmentTile(
          item: item,
          now: now,
          onTap: onTap == null ? null : () => onTap!(item),
          onAttend: onAttend == null ? null : () => onAttend!(item),
          onCancel: onCancel == null ? null : () => onCancel!(item),
          onNoShow: onNoShow == null ? null : () => onNoShow!(item),
        ),
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}
