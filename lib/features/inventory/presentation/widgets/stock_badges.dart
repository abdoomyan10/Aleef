import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/repositories/inventory_repository.dart';

class StockBadgesRow extends StatelessWidget {
  const StockBadgesRow({super.key, required this.badges});

  final List<StockBadge> badges;

  @override
  Widget build(BuildContext context) {
    final visible = badges.where((b) => b != StockBadge.ok).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: context.tokens.spacingS,
      runSpacing: context.tokens.spacingS,
      children: [for (final b in visible) StatusChip(kind: _kindFor(b), label: _labelFor(b))],
    );
  }

  AppStatusKind _kindFor(StockBadge badge) => switch (badge) {
    StockBadge.low => AppStatusKind.lowStock,
    StockBadge.expiring60 ||
    StockBadge.expiring30 ||
    StockBadge.expiring7 => AppStatusKind.expiring,
    StockBadge.expired => AppStatusKind.expired,
    StockBadge.ok => AppStatusKind.success,
  };

  String _labelFor(StockBadge badge) => switch (badge) {
    StockBadge.low => ArStrings.badgeLowStock,
    StockBadge.expiring60 => ArStrings.badgeExpiring60,
    StockBadge.expiring30 => ArStrings.badgeExpiring30,
    StockBadge.expiring7 => ArStrings.badgeExpiring7,
    StockBadge.expired => ArStrings.badgeExpired,
    StockBadge.ok => '-',
  };
}
