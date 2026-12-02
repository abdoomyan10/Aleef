import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/reminders_health_cubit.dart';

class RemindersHealthPage extends StatelessWidget {
  const RemindersHealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RemindersHealthCubit(getIt<ReminderScheduler>())..refresh(),
      child: const _RemindersHealthView(),
    );
  }
}

class _RemindersHealthView extends StatelessWidget {
  const _RemindersHealthView();

  String _permissionLabel(PermissionStatus s) {
    if (s.isGranted) return ArStrings.permissionGranted;
    if (s.isDenied || s.isPermanentlyDenied) return ArStrings.permissionDenied;
    return ArStrings.permissionUnknown;
  }

  String _boolLabel(bool granted) =>
      granted ? ArStrings.permissionGranted : ArStrings.permissionDenied;

  String _formatDateTime(DateTime dt) => DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);

  Future<void> _pickAndSchedule(BuildContext context) async {
    final delay = await showDialog<Duration>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text(ArStrings.pickScheduleDelay),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, const Duration(minutes: 1)),
            child: const Text(ArStrings.scheduleIn1Minute),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, const Duration(minutes: 3)),
            child: const Text(ArStrings.scheduleIn3Minutes),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, const Duration(minutes: 5)),
            child: const Text(ArStrings.scheduleIn5Minutes),
          ),
        ],
      ),
    );
    if (delay == null || !context.mounted) return;
    await context.read<RemindersHealthCubit>().scheduleTest(delay);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.remindersHealth)),
      body: BlocBuilder<RemindersHealthCubit, RemindersHealthState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(ArStrings.notificationPermission),
                subtitle: Text(_permissionLabel(state.permission)),
                trailing: TextButton(
                  onPressed: () => context.read<RemindersHealthCubit>().requestPermission(),
                  child: const Text('طلب الإذن'),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(ArStrings.exactAlarmPermission),
                subtitle: Text(_boolLabel(state.exactAlarmAllowed)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(ArStrings.batteryOptimizationStatus),
                subtitle: Text(_boolLabel(state.batteryOptimizationIgnored)),
              ),
              const SizedBox(height: AppTheme.spacingL),
              ElevatedButton(
                onPressed: () => context.read<RemindersHealthCubit>().sendTest(),
                child: const Text(ArStrings.sendTestNotification),
              ),
              const SizedBox(height: AppTheme.spacingM),
              ElevatedButton(
                onPressed: () => _pickAndSchedule(context),
                child: const Text(ArStrings.scheduleTestNotification),
              ),
              const SizedBox(height: AppTheme.spacingM),
              OutlinedButton(
                onPressed: () => context.read<RemindersHealthCubit>().rebuild(),
                child: const Text(ArStrings.rebuildReminders),
              ),
              if (state.exactAlarmDeniedMessage) ...[
                const SizedBox(height: AppTheme.spacingL),
                Text(ArStrings.exactAlarmDeniedHint, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppTheme.spacingS),
                OutlinedButton(
                  onPressed: () => context.read<RemindersHealthCubit>().openExactAlarmSettings(),
                  child: const Text(ArStrings.openExactAlarmSettings),
                ),
              ],
              if (state.lastScheduledAt != null) ...[
                const SizedBox(height: AppTheme.spacingL),
                Text(
                  '${ArStrings.lastScheduledAt}: ${_formatDateTime(state.lastScheduledAt!)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: AppTheme.spacingL),
              Text(
                ArStrings.pendingScheduledNotifications,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.spacingS),
              if (state.pending.isEmpty)
                Text(
                  ArStrings.noPendingNotifications,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                ...state.pending.map(
                  (item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.title ?? '#${item.id}'),
                    subtitle: Text(
                      item.fireAt != null ? _formatDateTime(item.fireAt!) : 'id=${item.id}',
                    ),
                  ),
                ),
              const SizedBox(height: AppTheme.spacingXL),
              Text(ArStrings.samsungBatteryHint, style: Theme.of(context).textTheme.bodyMedium),
              if (state.message != null) ...[
                const SizedBox(height: AppTheme.spacingL),
                Text(state.message!, style: Theme.of(context).textTheme.titleSmall),
              ],
            ],
          );
        },
      ),
    );
  }
}
