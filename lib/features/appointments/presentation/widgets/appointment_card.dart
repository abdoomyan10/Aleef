import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/status_chip.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onAttend,
    this.onCancel,
    this.onTap,
  });

  final Appointment appointment;
  final VoidCallback? onAttend;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;

  static String typeLabel(AppointmentType type) => switch (type) {
    AppointmentType.checkup => ArStrings.typeCheckup,
    AppointmentType.vaccine => ArStrings.typeVaccine,
    AppointmentType.surgery => ArStrings.typeSurgery,
    AppointmentType.followUp => ArStrings.typeFollowUp,
    AppointmentType.emergency => ArStrings.typeEmergency,
  };

  static String statusLabel(AppointmentStatus status) => switch (status) {
    AppointmentStatus.scheduled => ArStrings.statusScheduled,
    AppointmentStatus.attended => ArStrings.statusAttended,
    AppointmentStatus.cancelled => ArStrings.statusCancelled,
    AppointmentStatus.noShow => ArStrings.statusNoShow,
    AppointmentStatus.completed => ArStrings.statusAttended,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final time = DateFormat('HH:mm').format(appointment.startAt.toLocal());
    final canAct = appointment.status == AppointmentStatus.scheduled;
    final isEmergency = appointment.type == AppointmentType.emergency;

    return ListTile(
      onTap: onTap,
      title: Text(appointment.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$time · ${typeLabel(appointment.type)}'),
          SizedBox(height: tokens.spacingXS),
          Wrap(
            spacing: tokens.spacingS,
            runSpacing: tokens.spacingXS,
            children: [
              StatusChip(kind: appStatusFromAppointment(appointment.status)),
              if (isEmergency) const StatusChip(kind: AppStatusKind.emergency),
            ],
          ),
        ],
      ),
      isThreeLine: true,
      trailing: canAct
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onAttend != null)
                  IconButton(
                    tooltip: ArStrings.markAttended,
                    onPressed: onAttend,
                    icon: Icon(Icons.check_circle_outline, color: tokens.success),
                  ),
                if (onCancel != null)
                  IconButton(
                    tooltip: ArStrings.cancel,
                    onPressed: onCancel,
                    icon: Icon(Icons.cancel_outlined, color: tokens.error),
                  ),
              ],
            )
          : null,
    );
  }
}
