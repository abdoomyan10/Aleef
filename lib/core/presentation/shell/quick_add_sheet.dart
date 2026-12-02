import 'package:flutter/material.dart';

import '../../l10n/ar_strings.dart';
import '../../theme/app_tokens.dart';

class QuickAddItem {
  const QuickAddItem({required this.label, required this.icon, required this.path});

  final String label;
  final IconData icon;
  final String path;
}

/// 2×3 grid of quick-create actions shown from the shell FAB.
class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key, required this.onSelect});

  final ValueChanged<String> onSelect;

  static const items = <QuickAddItem>[
    QuickAddItem(
      label: ArStrings.addAppointment,
      icon: Icons.event_available_rounded,
      path: '/appointments/new',
    ),
    QuickAddItem(label: ArStrings.addVisit, icon: Icons.medical_services_rounded, path: '/owners'),
    QuickAddItem(
      label: ArStrings.addOwner,
      icon: Icons.person_add_alt_1_rounded,
      path: '/owners/new',
    ),
    QuickAddItem(label: ArStrings.addPatient, icon: Icons.pets_rounded, path: '/owners'),
    QuickAddItem(
      label: ArStrings.receiveStock,
      icon: Icons.inventory_2_rounded,
      path: '/inventory',
    ),
    QuickAddItem(
      label: ArStrings.doseCalculator,
      icon: Icons.calculate_rounded,
      path: '/pharmacy/dose-calculator',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ArStrings.quickAdd, style: Theme.of(context).textTheme.titleLarge),
        SizedBox(height: tokens.spacingL),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: tokens.spacingM,
          crossAxisSpacing: tokens.spacingM,
          childAspectRatio: 0.95,
          children: [
            for (final item in items)
              _QuickAddTile(label: item.label, icon: item.icon, onTap: () => onSelect(item.path)),
          ],
        ),
      ],
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.surfaceHigh,
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacingS),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: tokens.primary, size: 28),
              SizedBox(height: tokens.spacingS),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
