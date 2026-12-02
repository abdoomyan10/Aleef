import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'soft_card.dart';

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.elevated = true,
  });

  final String value;
  final String label;
  final IconData? icon;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SoftCard(
      elevated: elevated,
      padding: EdgeInsets.all(tokens.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: tokens.primary),
            SizedBox(height: tokens.spacingS),
          ],
          Text(value, style: Theme.of(context).textTheme.headlineLarge),
          SizedBox(height: tokens.spacingXS),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
