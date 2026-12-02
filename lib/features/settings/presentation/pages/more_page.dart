import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/gradient_header.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      body: Column(
        children: [
          const GradientHeader(title: ArStrings.more, style: GradientHeaderStyle.primary),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: const Text(ArStrings.appointmentDurations),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.push('/settings/appointment-durations'),
                ),
                Divider(height: 1, color: tokens.outline),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text(ArStrings.remindersHealth),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.push('/reminders/health'),
                ),
                Divider(height: 1, color: tokens.outline),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: const Text(ArStrings.doseCalculator),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.push('/pharmacy/dose-calculator'),
                ),
                if (kDebugMode) ...[
                  Divider(height: 1, color: tokens.outline),
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: const Text(ArStrings.themeGallery),
                    subtitle: const Text(ArStrings.themeGalleryHint),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => context.push('/debug/theme'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
