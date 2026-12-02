import 'package:permission_handler/permission_handler.dart';
import 'package:template/core/notifications/reminder_scheduler.dart';

class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({
    ScheduleTestResult Function(Duration delay)? scheduleResult,
    this.exactAllowed = true,
  }) : scheduleResult =
           scheduleResult ?? ((_) => ScheduleTestResult.scheduled(DateTime(2026, 12, 1, 12)));

  ScheduleTestResult Function(Duration delay) scheduleResult;
  bool exactAllowed;
  int scheduleCalls = 0;
  Duration? lastDelay;
  int rebuildCalls = 0;
  final pending = <PendingScheduledItem>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<PermissionStatus> notificationPermissionStatus() async => PermissionStatus.granted;

  @override
  Future<ReminderPermissionSnapshot> permissionSnapshot() async {
    return ReminderPermissionSnapshot(
      notification: PermissionStatus.granted,
      exactAlarmAllowed: exactAllowed,
      batteryOptimizationIgnored: false,
    );
  }

  @override
  Future<bool> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<void> openExactAlarmSettings() async {}

  @override
  Future<void> rebuildAll() async {
    rebuildCalls++;
  }

  @override
  Future<void> showTestNotification() async {}

  @override
  Future<ScheduleTestResult> scheduleTestReminder(Duration delay) async {
    scheduleCalls++;
    lastDelay = delay;
    return scheduleResult(delay);
  }

  @override
  Future<List<PendingScheduledItem>> pendingScheduled() async => List.of(pending);
}
