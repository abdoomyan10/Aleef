import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/repositories/patients_repository.dart';

class PatientHeroHeader extends StatelessWidget {
  const PatientHeroHeader({
    super.key,
    required this.details,
    this.ageLabel,
    this.lastWeightKg,
    this.onEdit,
  });

  final PatientDetails details;
  final String? ageLabel;
  final double? lastWeightKg;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final p = details.patient;
    final sexLabel = switch (p.sex) {
      'male' => ArStrings.male,
      'female' => ArStrings.female,
      _ => null,
    };
    final meta = [details.species.nameAr, ?details.breed?.nameAr, ?sexLabel].join(' · ');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: tokens.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(tokens.radiusSheet)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacingL,
        tokens.spacingXXL,
        tokens.spacingL,
        tokens.spacingL,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.arrow_back_rounded, color: tokens.onPrimary),
                ),
                const Spacer(),
                if (onEdit != null)
                  IconButton(
                    tooltip: ArStrings.editPatient,
                    onPressed: onEdit,
                    icon: Icon(Icons.edit_rounded, color: tokens.onPrimary),
                  ),
                PopupMenuButton<String>(
                  tooltip: ArStrings.more,
                  icon: Icon(Icons.more_vert_rounded, color: tokens.onPrimary),
                  onSelected: (v) {
                    if (v == 'edit') onEdit?.call();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text(ArStrings.editPatient)),
                  ],
                ),
              ],
            ),
            Hero(
              tag: 'patient-avatar-${p.id}',
              child: SpeciesAvatar(
                speciesName: details.species.nameAr,
                isEquine: details.species.isEquine,
                size: 96.w,
              ),
            ),
            SizedBox(height: tokens.spacingM),
            Text(
              p.name,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: tokens.onPrimary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: tokens.spacingXS),
            Text(
              meta,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: tokens.onPrimary.withValues(alpha: 0.9)),
            ),
            SizedBox(height: tokens.spacingM),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: tokens.spacingS,
              runSpacing: tokens.spacingXS,
              children: [
                if (ageLabel != null) StatusChip(kind: AppStatusKind.scheduled, label: ageLabel),
                if (lastWeightKg != null)
                  StatusChip(
                    kind: AppStatusKind.success,
                    label: ArStrings.weightKgLabel(lastWeightKg!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
