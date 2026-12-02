import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../domain/repositories/patients_repository.dart';

class PatientOverviewTab extends StatelessWidget {
  const PatientOverviewTab({
    super.key,
    required this.details,
    this.lastVisit,
    this.nextAppointment,
    this.lastWeight,
  });

  final PatientDetails details;
  final Visit? lastVisit;
  final Appointment? nextAppointment;
  final PatientWeight? lastWeight;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    return ListView(
      padding: EdgeInsets.all(tokens.spacingL),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ArStrings.lastVisit, style: Theme.of(context).textTheme.labelLarge),
              SizedBox(height: tokens.spacingS),
              Text(
                lastVisit == null
                    ? ArStrings.noLastVisit
                    : [
                        fmt.format(lastVisit!.visitedAt.toLocal()),
                        if (lastVisit!.chiefComplaint != null) lastVisit!.chiefComplaint!,
                        if (lastVisit!.diagnosis != null) lastVisit!.diagnosis!,
                      ].join(' · '),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spacingM),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ArStrings.nextAppointment, style: Theme.of(context).textTheme.labelLarge),
              SizedBox(height: tokens.spacingS),
              Text(
                nextAppointment == null
                    ? ArStrings.noNextAppointment
                    : '${fmt.format(nextAppointment!.startAt.toLocal())} · ${nextAppointment!.title}',
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spacingM),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ArStrings.lastWeight, style: Theme.of(context).textTheme.labelLarge),
              SizedBox(height: tokens.spacingS),
              Text(
                lastWeight == null
                    ? ArStrings.emptyWeights
                    : ArStrings.weightKgLabel(lastWeight!.weightGrams / 1000.0),
              ),
            ],
          ),
        ),
        if (details.species.isEquine) ...[
          SizedBox(height: tokens.spacingM),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ArStrings.equineFields, style: Theme.of(context).textTheme.labelLarge),
                SizedBox(height: tokens.spacingS),
                if (details.location != null)
                  Text('${ArStrings.location}: ${details.location!.name}'),
                if (details.patient.usage != null)
                  Text('${ArStrings.usage}: ${details.patient.usage!.name}'),
                if (details.patient.passportNo != null)
                  Text('${ArStrings.passportNo}: ${details.patient.passportNo}'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
