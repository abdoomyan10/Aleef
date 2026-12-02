import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/seed/demo_data_seeder.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/gradient_header.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  Future<void> _seedDemo(BuildContext context) async {
    try {
      await DemoDataSeeder.seed(getIt<AppDatabase>());
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(ArStrings.seedDemoDataDone)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${ArStrings.errorGeneric}: $e')));
    }
  }

  Future<void> _clearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(ArStrings.clearAllData),
        content: const Text(ArStrings.clearAllDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(ArStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(ArStrings.confirm),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await DemoDataSeeder.clearClinicData(getIt<AppDatabase>());
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(ArStrings.clearAllDataDone)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${ArStrings.errorGeneric}: $e')));
    }
  }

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
                  Divider(height: 1, color: tokens.outline),
                  ListTile(
                    leading: const Icon(Icons.dataset_outlined),
                    title: const Text(ArStrings.seedDemoData),
                    onTap: () => _seedDemo(context),
                  ),
                  Divider(height: 1, color: tokens.outline),
                  ListTile(
                    leading: Icon(Icons.delete_forever_outlined, color: tokens.error),
                    title: Text(ArStrings.clearAllData, style: TextStyle(color: tokens.error)),
                    onTap: () => _clearAll(context),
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
