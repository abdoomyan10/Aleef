import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../domain/repositories/patients_repository.dart';

class PatientInfoTab extends StatelessWidget {
  const PatientInfoTab({super.key, required this.details});

  final PatientDetails details;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final p = details.patient;
    final sexLabel = switch (p.sex) {
      'male' => ArStrings.male,
      'female' => ArStrings.female,
      _ => p.sex,
    };

    return ListView(
      padding: EdgeInsets.all(tokens.spacingL),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ArStrings.sectionBasic, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: tokens.spacingS),
              _InfoRow(label: ArStrings.name, value: p.name),
              _InfoRow(label: ArStrings.species, value: details.species.nameAr),
              if (details.breed != null)
                _InfoRow(label: ArStrings.breed, value: details.breed!.nameAr),
              if (sexLabel != null) _InfoRow(label: ArStrings.sex, value: sexLabel),
              if (p.birthDate != null)
                _InfoRow(
                  label: ArStrings.birthDate,
                  value: DateFormat('yyyy-MM-dd').format(p.birthDate!.toLocal()),
                ),
            ],
          ),
        ),
        SizedBox(height: tokens.spacingM),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ArStrings.sectionDetails, style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: tokens.spacingS),
              if (p.color != null) _InfoRow(label: ArStrings.color, value: p.color!),
              if (p.microchip != null) _InfoRow(label: ArStrings.microchip, value: p.microchip!),
              if (p.notes != null && p.notes!.isNotEmpty)
                _InfoRow(label: ArStrings.notes, value: p.notes!),
            ],
          ),
        ),
        if (details.species.isEquine) ...[
          SizedBox(height: tokens.spacingM),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ArStrings.sectionEquine, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: tokens.spacingS),
                if (p.passportNo != null)
                  _InfoRow(label: ArStrings.passportNo, value: p.passportNo!),
                if (p.usage != null) _InfoRow(label: ArStrings.usage, value: p.usage!.name),
                if (details.location != null)
                  _InfoRow(label: ArStrings.location, value: details.location!.name),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
