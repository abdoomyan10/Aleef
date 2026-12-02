import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';

class VisitTimeline extends StatelessWidget {
  const VisitTimeline({super.key, required this.visits, this.onTap});

  final List<Visit> visits;
  final ValueChanged<Visit>? onTap;

  @override
  Widget build(BuildContext context) {
    if (visits.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingL),
        child: Text(ArStrings.emptyVisits),
      );
    }
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visits.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final v = visits[index];
        final kind = v.kind == VisitKind.field ? ArStrings.fieldVisit : ArStrings.clinicVisit;
        return ListTile(
          title: Text(fmt.format(v.visitedAt.toLocal())),
          subtitle: Text(
            [
              kind,
              if (v.chiefComplaint != null && v.chiefComplaint!.isNotEmpty) v.chiefComplaint!,
            ].join(' · '),
          ),
          trailing: const Icon(Icons.chevron_left),
          onTap: onTap == null ? null : () => onTap!(v),
        );
      },
    );
  }
}
