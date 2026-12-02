import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/ar_strings.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.more)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text(ArStrings.appointmentDurations),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push('/settings/appointment-durations'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text(ArStrings.remindersHealth),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push('/reminders/health'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: const Text(ArStrings.doseCalculator),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push('/pharmacy/dose-calculator'),
          ),
        ],
      ),
    );
  }
}
