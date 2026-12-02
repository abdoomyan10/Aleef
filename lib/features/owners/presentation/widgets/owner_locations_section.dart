import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';

class OwnerLocationsSection extends StatelessWidget {
  const OwnerLocationsSection({super.key, required this.locations});

  final List<Location> locations;

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) return const SizedBox.shrink();
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ArStrings.locationsSection, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: tokens.spacingS),
        for (final loc in locations)
          SoftCard(
            elevated: false,
            margin: EdgeInsetsDirectional.only(bottom: tokens.spacingS),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.name, style: Theme.of(context).textTheme.titleSmall),
                if (loc.address != null && loc.address!.isNotEmpty)
                  Text(
                    loc.address!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
