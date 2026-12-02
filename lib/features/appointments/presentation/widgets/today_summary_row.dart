import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../cubit/today_appointments_cubit.dart';

class TodaySummaryRow extends StatelessWidget {
  const TodaySummaryRow({super.key, required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: 108.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
        children: [
          SizedBox(
            width: 112.w,
            child: StatTile(
              value: '${summary.total}',
              label: ArStrings.summaryTotal,
              icon: Icons.event_note_rounded,
            ),
          ),
          SizedBox(width: tokens.spacingS),
          SizedBox(
            width: 112.w,
            child: StatTile(
              value: '${summary.waiting}',
              label: ArStrings.summaryWaiting,
              icon: Icons.hourglass_top_rounded,
            ),
          ),
          SizedBox(width: tokens.spacingS),
          SizedBox(
            width: 112.w,
            child: StatTile(
              value: '${summary.done}',
              label: ArStrings.summaryDone,
              icon: Icons.check_circle_outline_rounded,
            ),
          ),
          SizedBox(width: tokens.spacingS),
          SizedBox(
            width: 112.w,
            child: StatTile(
              value: '${summary.stockAlerts}',
              label: ArStrings.summaryAlerts,
              icon: Icons.warning_amber_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
