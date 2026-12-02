import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../database/tables/app_enums.dart';

/// A pending OS notification matched with its DB `fireAt` when available.
class PendingScheduledItem {
  const PendingScheduledItem({required this.id, this.title, this.body, this.fireAt});

  final int id;
  final String? title;
  final String? body;
  final DateTime? fireAt;
}

/// Outcome of [ReminderScheduler.scheduleTestReminder].
class ScheduleTestResult {
  const ScheduleTestResult._({required this.exactAlarmDenied, this.fireAt});

  const ScheduleTestResult.scheduled(DateTime fireAt)
    : this._(exactAlarmDenied: false, fireAt: fireAt);

  const ScheduleTestResult.exactAlarmDenied() : this._(exactAlarmDenied: true);

  final bool exactAlarmDenied;
  final DateTime? fireAt;
}

/// Aggregated permission / capability flags for the health screen.
class ReminderPermissionSnapshot {
  const ReminderPermissionSnapshot({
    required this.notification,
    required this.exactAlarmAllowed,
    required this.batteryOptimizationIgnored,
  });

  final PermissionStatus notification;
  final bool exactAlarmAllowed;
  final bool batteryOptimizationIgnored;
}

/// Schedules local notifications from the `reminders` table.
abstract class ReminderScheduler {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<PermissionStatus> notificationPermissionStatus();
  Future<ReminderPermissionSnapshot> permissionSnapshot();
  Future<bool> canScheduleExactNotifications();
  Future<void> openExactAlarmSettings();
  Future<void> rebuildAll();
  Future<void> showTestNotification();
  Future<ScheduleTestResult> scheduleTestReminder(Duration delay);
  Future<List<PendingScheduledItem>> pendingScheduled();
}

class ReminderSchedulerImpl implements ReminderScheduler {
  ReminderSchedulerImpl({required AppDatabase db, FlutterLocalNotificationsPlugin? plugin})
    : _db = db,
      _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final AppDatabase _db;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _appointmentsChannel = AndroidNotificationChannel(
    'aleef_appointments',
    'المواعيد',
    description: 'تذكيرات مواعيد العيادة',
    importance: Importance.high,
  );
  static const _vaccinesChannel = AndroidNotificationChannel(
    'aleef_vaccines',
    'اللقاحات',
    description: 'تذكيرات اللقاحات',
    importance: Importance.high,
  );
  static const _stockChannel = AndroidNotificationChannel(
    'aleef_stock',
    'المخزون',
    description: 'تنبيهات المخزون والصلاحية',
    importance: Importance.high,
  );
  static const _debtsChannel = AndroidNotificationChannel(
    'aleef_debts',
    'الديون',
    description: 'تذكيرات ديون الملاك',
    importance: Importance.high,
  );
  static const _testChannel = AndroidNotificationChannel(
    'aleef_test',
    'اختبار',
    description: 'إشعارات اختبار الجدولة',
    importance: Importance.high,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (e, st) {
      debugPrint('Timezone init fallback UTC: $e\n$st');
      tz.setLocalLocation(tz.UTC);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));

    final androidPlugin = _android;
    await androidPlugin?.createNotificationChannel(_appointmentsChannel);
    await androidPlugin?.createNotificationChannel(_vaccinesChannel);
    await androidPlugin?.createNotificationChannel(_stockChannel);
    await androidPlugin?.createNotificationChannel(_debtsChannel);
    await androidPlugin?.createNotificationChannel(_testChannel);

    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    final status = await Permission.notification.request();
    await _android?.requestExactAlarmsPermission();
    return status.isGranted;
  }

  @override
  Future<PermissionStatus> notificationPermissionStatus() {
    return Permission.notification.status;
  }

  @override
  Future<ReminderPermissionSnapshot> permissionSnapshot() async {
    final notification = await Permission.notification.status;
    final exact = await canScheduleExactNotifications();
    final battery = await Permission.ignoreBatteryOptimizations.status;
    return ReminderPermissionSnapshot(
      notification: notification,
      exactAlarmAllowed: exact,
      batteryOptimizationIgnored: battery.isGranted,
    );
  }

  @override
  Future<bool> canScheduleExactNotifications() async {
    final android = _android;
    if (android == null) return true;
    return await android.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> openExactAlarmSettings() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> rebuildAll() async {
    if (!_initialized) await initialize();

    await _plugin.cancelAll();

    final now = DateTime.now();
    final horizon = now.add(const Duration(days: 60));

    final allPending = await (_db.select(
      _db.reminders,
    )..where((t) => t.status.equalsValue(ReminderStatus.pending))).get();

    final rows = allPending
        .where((r) => !r.fireAt.isBefore(now) && !r.fireAt.isAfter(horizon))
        .toList();

    developer.log(
      'rebuildAll: scheduling ${rows.length} pending reminder(s)',
      name: 'ReminderScheduler',
    );

    for (final row in rows) {
      final channel = _channelFor(row.kind);
      await _plugin.zonedSchedule(
        row.id,
        row.title,
        row.body,
        tz.TZDateTime.from(row.fireAt, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      developer.log(
        'rebuildAll: scheduled id=${row.id} kind=${row.kind.name} fireAt=${row.fireAt.toIso8601String()}',
        name: 'ReminderScheduler',
      );
    }
  }

  @override
  Future<ScheduleTestResult> scheduleTestReminder(Duration delay) async {
    if (!_initialized) await initialize();

    final allowed = await canScheduleExactNotifications();
    if (!allowed) {
      developer.log(
        'scheduleTestReminder: exact alarm denied; skip insert',
        name: 'ReminderScheduler',
      );
      return const ScheduleTestResult.exactAlarmDenied();
    }

    final now = DateTime.now();
    final fireAt = now.add(delay);
    final sourceId = now.millisecondsSinceEpoch;

    final id = await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            kind: ReminderKind.test,
            sourceType: ReminderSourceType.test,
            sourceId: sourceId,
            fireAt: fireAt,
            title: 'أليف — اختبار جدولة',
            body: const Value('إشعار تجريبي مجدول عبر مسار التذكيرات'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    developer.log(
      'scheduleTestReminder: inserted id=$id fireAt=${fireAt.toIso8601String()} delay=${delay.inMinutes}m',
      name: 'ReminderScheduler',
    );

    await rebuildAll();
    return ScheduleTestResult.scheduled(fireAt);
  }

  @override
  Future<List<PendingScheduledItem>> pendingScheduled() async {
    if (!_initialized) await initialize();

    final pending = await _plugin.pendingNotificationRequests();
    final ids = pending.map((p) => p.id).toSet();
    if (ids.isEmpty) return const [];

    final rows = await (_db.select(_db.reminders)..where((t) => t.id.isIn(ids))).get();
    final byId = {for (final r in rows) r.id: r};

    return [
      for (final p in pending)
        PendingScheduledItem(id: p.id, title: p.title, body: p.body, fireAt: byId[p.id]?.fireAt),
    ];
  }

  @override
  Future<void> showTestNotification() async {
    if (!_initialized) await initialize();
    await _plugin.show(
      999001,
      'أليف — اختبار',
      'هذا إشعار تجريبي. التذكيرات تعمل.',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _appointmentsChannel.id,
          _appointmentsChannel.name,
          channelDescription: _appointmentsChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  AndroidNotificationChannel _channelFor(ReminderKind kind) {
    return switch (kind) {
      ReminderKind.appointment => _appointmentsChannel,
      ReminderKind.vaccine => _vaccinesChannel,
      ReminderKind.stock => _stockChannel,
      ReminderKind.debt => _debtsChannel,
      ReminderKind.test => _testChannel,
    };
  }
}
