import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/repositories/inventory_repository.dart';

class StockBadgesRow extends StatelessWidget {
  const StockBadgesRow({super.key, required this.badges});

  final List<StockBadge> badges;

  @override
  Widget build(BuildContext context) {
    final visible = badges.where((b) => b != StockBadge.ok).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppTheme.spacingS,
      runSpacing: AppTheme.spacingS,
      children: [for (final b in visible) _chip(context, b)],
    );
  }

  Widget _chip(BuildContext context, StockBadge badge) {
    late final String label;
    late final Color color;
    switch (badge) {
      case StockBadge.low:
        label = ArStrings.badgeLowStock;
        color = Colors.orange;
      case StockBadge.expiring60:
        label = ArStrings.badgeExpiring60;
        color = Colors.amber;
      case StockBadge.expiring30:
        label = ArStrings.badgeExpiring30;
        color = Colors.deepOrange;
      case StockBadge.expiring7:
        label = ArStrings.badgeExpiring7;
        color = Colors.red;
      case StockBadge.expired:
        label = ArStrings.badgeExpired;
        color = Colors.red.shade900;
      case StockBadge.ok:
        label = '-';
        color = Colors.green;
    }
    return Chip(
      label: Text(label, style: Theme.of(context).textTheme.labelSmall),
      backgroundColor: color.withValues(alpha: 0.15),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }
}
