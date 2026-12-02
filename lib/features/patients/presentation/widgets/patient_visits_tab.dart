import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../visits/domain/repositories/visits_repository.dart';

class PatientVisitsTab extends StatelessWidget {
  const PatientVisitsTab({
    super.key,
    required this.visits,
    required this.expandedVisitId,
    this.expandedDetails,
    required this.onToggle,
    this.onOpenVisit,
  });

  final List<Visit> visits;
  final int? expandedVisitId;
  final VisitDetails? expandedDetails;
  final ValueChanged<int> onToggle;
  final ValueChanged<Visit>? onOpenVisit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (visits.isEmpty) {
      return const Center(child: Text(ArStrings.emptyVisits));
    }
    return ListView.builder(
      padding: EdgeInsets.all(tokens.spacingL),
      itemCount: visits.length,
      itemBuilder: (context, index) {
        final v = visits[index];
        final expanded = expandedVisitId == v.id;
        final isField = v.kind == VisitKind.field;
        final color = isField ? tokens.warm : tokens.primary;
        return Padding(
          padding: EdgeInsetsDirectional.only(bottom: tokens.spacingM),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  Container(width: 2, height: 72, color: tokens.outline.withValues(alpha: 0.5)),
                ],
              ),
              SizedBox(width: tokens.spacingM),
              Expanded(
                child: SoftCard(
                  elevated: false,
                  onTap: () => onToggle(v.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormat('yyyy-MM-dd HH:mm').format(v.visitedAt.toLocal()),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          if (isField)
                            Icon(Icons.location_on_outlined, size: 16, color: tokens.warm),
                          IconButton(
                            tooltip: ArStrings.visitDetails,
                            onPressed: onOpenVisit == null ? null : () => onOpenVisit!(v),
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          ),
                        ],
                      ),
                      if (v.chiefComplaint != null && v.chiefComplaint!.isNotEmpty)
                        Text(v.chiefComplaint!, maxLines: 2, overflow: TextOverflow.ellipsis),
                      if (v.diagnosis != null && v.diagnosis!.isNotEmpty)
                        Text(
                          v.diagnosis!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                        ),
                      if (expanded && expandedDetails != null) ...[
                        SizedBox(height: tokens.spacingM),
                        if (expandedDetails!.visit.examination != null)
                          Text('${ArStrings.examination}: ${expandedDetails!.visit.examination}'),
                        if (expandedDetails!.visit.treatment != null)
                          Text('${ArStrings.treatment}: ${expandedDetails!.visit.treatment}'),
                        if (expandedDetails!.attachments.isNotEmpty) ...[
                          SizedBox(height: tokens.spacingS),
                          Text(
                            ArStrings.attachments,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          SizedBox(height: tokens.spacingS),
                          SizedBox(
                            height: 72,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: expandedDetails!.attachments.length,
                              separatorBuilder: (_, _) => SizedBox(width: tokens.spacingS),
                              itemBuilder: (context, i) {
                                final path = expandedDetails!.attachments[i].filePath;
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(tokens.radiusS),
                                  child: Image.file(
                                    File(path),
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    cacheWidth: 144,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 72,
                                      height: 72,
                                      color: tokens.surfaceHigh,
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        color: tokens.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
