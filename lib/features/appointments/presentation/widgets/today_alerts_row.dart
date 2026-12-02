import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../cubit/today_appointments_cubit.dart';

class TodayAlertsRow extends StatelessWidget {
  const TodayAlertsRow({super.key, required this.alerts, this.onTap});

  final List<StockAlertVm> alerts;
  final ValueChanged<StockAlertVm>? onTap;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
          child: Text(ArStrings.stockAlertsSection, style: Theme.of(context).textTheme.titleMedium),
        ),
        SizedBox(height: tokens.spacingS),
        SizedBox(
          height: 88.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
            itemCount: alerts.length,
            separatorBuilder: (_, _) => SizedBox(width: tokens.spacingS),
            itemBuilder: (context, index) {
              final alert = alerts[index];
              final warm = alert.badge == StockBadge.expired || alert.badge == StockBadge.low;
              return Material(
                color: warm
                    ? tokens.warm.withValues(alpha: 0.12)
                    : tokens.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(tokens.radiusCard),
                child: InkWell(
                  onTap: onTap == null ? null : () => onTap!(alert),
                  borderRadius: BorderRadius.circular(tokens.radiusCard),
                  child: Container(
                    width: 180.w,
                    padding: EdgeInsets.all(tokens.spacingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.productName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        SizedBox(height: tokens.spacingS),
                        StatusChip(kind: _kindFor(alert.badge)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  AppStatusKind _kindFor(StockBadge badge) => switch (badge) {
    StockBadge.low => AppStatusKind.lowStock,
    StockBadge.expired => AppStatusKind.expired,
    StockBadge.expiring7 ||
    StockBadge.expiring30 ||
    StockBadge.expiring60 => AppStatusKind.expiring,
    StockBadge.ok => AppStatusKind.success,
  };
}
