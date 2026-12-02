import 'package:drift/drift.dart' show Value;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/notifications/reminder_scheduler.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/test_database.dart';

class MockFlutterLocalNotificationsPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

class MockAndroidFlutterLocalNotificationsPlugin extends Mock
    implements AndroidFlutterLocalNotificationsPlugin {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MockFlutterLocalNotificationsPlugin plugin;
  late ReminderSchedulerImpl scheduler;

  setUpAll(() {
    registerFallbackValue(const InitializationSettings());
    registerFallbackValue(tz.TZDateTime.utc(2026));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.exactAllowWhileIdle);
    registerFallbackValue(const AndroidNotificationChannel('fallback', 'fallback'));
  });

  setUp(() async {
    db = await openTestDatabase();
    plugin = MockFlutterLocalNotificationsPlugin();

    when(() => plugin.initialize(any())).thenAnswer((_) async => true);
    when(() => plugin.cancelAll()).thenAnswer((_) async {});
    when(
      () => plugin.zonedSchedule(
        any(),
        any(),
        any(),
        any(),
        any(),
        androidScheduleMode: any(named: 'androidScheduleMode'),
      ),
    ).thenAnswer((_) async {});
    when(() => plugin.pendingNotificationRequests()).thenAnswer((_) async => []);
    when(
      () => plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>(),
    ).thenReturn(null);

    scheduler = ReminderSchedulerImpl(db: db, plugin: plugin);
  });

  tearDown(() async {
    await db.close();
  });

  test('scheduleTestReminder inserts kind=test then calls rebuildAll path', () async {
    final before = DateTime.now();
    final result = await scheduler.scheduleTestReminder(const Duration(minutes: 5));
    final after = DateTime.now();

    expect(result.exactAlarmDenied, isFalse);
    expect(result.fireAt, isNotNull);
    expect(result.fireAt!.isAfter(before), isTrue);
    expect(result.fireAt!.difference(before).inMinutes, greaterThanOrEqualTo(4));

    final rows = await db.select(db.reminders).get();
    expect(rows, hasLength(1));
    expect(rows.single.kind, ReminderKind.test);
    expect(rows.single.sourceType, ReminderSourceType.test);
    expect(rows.single.status, ReminderStatus.pending);
    expect(rows.single.fireAt.isAfter(before), isTrue);
    expect(rows.single.fireAt.isBefore(after.add(const Duration(minutes: 6))), isTrue);

    verify(() => plugin.cancelAll()).called(1);
    verify(
      () => plugin.zonedSchedule(
        rows.single.id,
        any(),
        any(),
        any(),
        any(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      ),
    ).called(1);
  });

  test('scheduleTestReminder skips insert when exact alarms denied', () async {
    final android = MockAndroidFlutterLocalNotificationsPlugin();
    when(() => android.canScheduleExactNotifications()).thenAnswer((_) async => false);
    when(() => android.createNotificationChannel(any())).thenAnswer((_) async {});
    when(
      () => plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>(),
    ).thenReturn(android);

    final result = await scheduler.scheduleTestReminder(const Duration(minutes: 1));

    expect(result.exactAlarmDenied, isTrue);
    expect(await db.select(db.reminders).get(), isEmpty);
    verifyNever(() => plugin.cancelAll());
    verifyNever(
      () => plugin.zonedSchedule(
        any(),
        any(),
        any(),
        any(),
        any(),
        androidScheduleMode: any(named: 'androidScheduleMode'),
      ),
    );
  });

  test('pendingScheduled joins plugin pending ids with reminder fireAt', () async {
    final now = DateTime.now();
    final fireAt = DateTime(2026, 12, 1, 16, 0, 0);
    final id = await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            kind: ReminderKind.test,
            sourceType: ReminderSourceType.test,
            sourceId: 42,
            fireAt: fireAt,
            title: 'مجدول',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    when(
      () => plugin.pendingNotificationRequests(),
    ).thenAnswer((_) async => [PendingNotificationRequest(id, 'مجدول', 'body', null)]);

    await scheduler.initialize();
    final pending = await scheduler.pendingScheduled();

    expect(pending, hasLength(1));
    expect(pending.single.id, id);
    expect(pending.single.title, 'مجدول');
    expect(pending.single.fireAt, fireAt);
  });
}
