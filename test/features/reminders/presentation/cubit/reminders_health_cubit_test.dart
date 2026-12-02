import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:template/core/notifications/reminder_scheduler.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/reminders/presentation/cubit/reminders_health_cubit.dart';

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

void main() {
  test('RemindersHealthCubit scheduleTest stores fireAt when scheduler succeeds', () async {
    final fireAt = DateTime(2026, 12, 1, 15, 40);
    final fake = FakeReminderScheduler(scheduleResult: (_) => ScheduleTestResult.scheduled(fireAt));
    final cubit = RemindersHealthCubit(fake);
    addTearDown(cubit.close);

    final expectation = expectLater(
      cubit.stream.map((s) => s.status),
      emitsInOrder([RequestStatus.loading, RequestStatus.success]),
    );

    await cubit.scheduleTest(const Duration(minutes: 3));
    await expectation;

    expect(fake.scheduleCalls, 1);
    expect(fake.lastDelay, const Duration(minutes: 3));
    expect(cubit.state.lastScheduledAt, fireAt);
    expect(cubit.state.exactAlarmDeniedMessage, isFalse);
  });

  test('RemindersHealthCubit scheduleTest sets denied flag when exact alarm blocked', () async {
    final fake = FakeReminderScheduler(
      exactAllowed: false,
      scheduleResult: (_) => const ScheduleTestResult.exactAlarmDenied(),
    );
    final cubit = RemindersHealthCubit(fake);
    addTearDown(cubit.close);

    await cubit.scheduleTest(const Duration(minutes: 1));

    expect(fake.scheduleCalls, 1);
    expect(cubit.state.exactAlarmDeniedMessage, isTrue);
    expect(cubit.state.status, RequestStatus.failed);
    expect(cubit.state.lastScheduledAt, isNull);
  });

  test('RemindersHealthCubit refresh loads permissions and pending list', () async {
    final fake = FakeReminderScheduler()
      ..pending.add(
        PendingScheduledItem(id: 7, title: 'اختبار', fireAt: DateTime(2026, 12, 1, 16, 0)),
      );
    final cubit = RemindersHealthCubit(fake);
    addTearDown(cubit.close);

    await cubit.refresh();

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.permission, PermissionStatus.granted);
    expect(cubit.state.exactAlarmAllowed, isTrue);
    expect(cubit.state.pending, hasLength(1));
    expect(cubit.state.pending.single.id, 7);
  });
}
