import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../cubit/today_appointments_cubit.dart';
import 'appointment_card.dart';

class TimelineAppointmentTile extends StatelessWidget {
  const TimelineAppointmentTile({
    super.key,
    required this.item,
    required this.now,
    this.onTap,
    this.onAttend,
    this.onCancel,
    this.onNoShow,
  });

  final DayAppointmentVm item;
  final DateTime now;
  final VoidCallback? onTap;
  final VoidCallback? onAttend;
  final VoidCallback? onCancel;
  final VoidCallback? onNoShow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final a = item.appointment;
    final time = DateFormat('HH:mm').format(a.startAt.toLocal());
    final canAct = a.status == AppointmentStatus.scheduled;
    final inProgress = _isInProgress(a);
    final done = a.status == AppointmentStatus.attended || a.status == AppointmentStatus.completed;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(bottom: tokens.spacingL),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              child: Text(
                time,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: done ? tokens.textSecondary : tokens.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: a.type == AppointmentType.emergency
                        ? tokens.error
                        : (inProgress ? tokens.primary : tokens.outline),
                    border: Border.all(color: tokens.surface, width: 2),
                  ),
                ),
                Container(width: 2, height: 56, color: tokens.outline.withValues(alpha: 0.6)),
              ],
            ),
            SizedBox(width: tokens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SpeciesAvatar(
                        speciesName: item.speciesName,
                        isEquine: item.isEquine,
                        size: 36,
                      ),
                      SizedBox(width: tokens.spacingS),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.patientName, style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              '${item.ownerName} · ${AppointmentCard.typeLabel(a.type)}',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (canAct)
                        PopupMenuButton<String>(
                          tooltip: ArStrings.more,
                          onSelected: (v) {
                            switch (v) {
                              case 'attend':
                                onAttend?.call();
                              case 'noShow':
                                onNoShow?.call();
                              case 'cancel':
                                onCancel?.call();
                            }
                          },
                          itemBuilder: (_) => [
                            if (onAttend != null)
                              const PopupMenuItem(
                                value: 'attend',
                                child: Text(ArStrings.markAttended),
                              ),
                            if (onNoShow != null)
                              const PopupMenuItem(
                                value: 'noShow',
                                child: Text(ArStrings.markNoShowAction),
                              ),
                            if (onCancel != null)
                              const PopupMenuItem(value: 'cancel', child: Text(ArStrings.cancel)),
                          ],
                          icon: Icon(Icons.more_vert_rounded, color: tokens.textSecondary),
                        ),
                    ],
                  ),
                  SizedBox(height: tokens.spacingS),
                  Wrap(
                    spacing: tokens.spacingS,
                    runSpacing: tokens.spacingXS,
                    children: [
                      StatusChip(kind: appStatusFromAppointment(a.status)),
                      if (a.type == AppointmentType.emergency)
                        const StatusChip(kind: AppStatusKind.emergency),
                      if (item.hasLocation)
                        const StatusChip(
                          kind: AppStatusKind.scheduled,
                          label: ArStrings.fieldVisitShort,
                        ),
                      if (inProgress)
                        const StatusChip(
                          kind: AppStatusKind.scheduled,
                          label: ArStrings.inProgress,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isInProgress(Appointment a) {
    if (a.status != AppointmentStatus.scheduled) return false;
    final start = a.startAt;
    final end = a.endAt ?? a.startAt.add(const Duration(minutes: 30));
    return !now.isBefore(start) && now.isBefore(end);
  }
}
