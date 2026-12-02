import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../cubit/today_appointments_cubit.dart';
import 'appointment_card.dart';

class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({super.key, required this.item, this.onAttend});

  final DayAppointmentVm item;
  final VoidCallback? onAttend;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final a = item.appointment;
    final time = DateFormat('HH:mm').format(a.startAt.toLocal());

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ArStrings.nextUp,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: tokens.textSecondary),
            ),
            SizedBox(height: tokens.spacingM),
            Row(
              children: [
                SpeciesAvatar(speciesName: item.speciesName, isEquine: item.isEquine, size: 44),
                SizedBox(width: tokens.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.patientName, style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '$time · ${AppointmentCard.typeLabel(a.type)} · ${item.ownerName}',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onAttend != null) ...[
              SizedBox(height: tokens.spacingM),
              GradientButton(label: ArStrings.markAttended, onPressed: onAttend),
            ],
          ],
        ),
      ),
    );
  }
}
