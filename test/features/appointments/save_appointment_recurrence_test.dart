import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/appointments/data/repositories/appointments_repository_impl.dart';
import 'package:template/features/appointments/domain/recurrence.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/settings/data/repositories/settings_repository_impl.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/test_database.dart';

void main() {
  group('generateRecurrenceStarts', () {
    test('weekly materialises within horizon and until', () {
      final start = DateTime(2026, 1, 1, 9);
      final rule = RecurrenceRule(
        freq: RecurrenceFreq.weekly,
        interval: 1,
        until: DateTime(2026, 1, 29),
      );
      final starts = generateRecurrenceStarts(start: start, rule: rule);
      expect(starts, hasLength(5)); // Jan 1,8,15,22,29
      expect(starts.first, start);
      expect(starts.last, DateTime(2026, 1, 29, 9));
    });

    test('every_n_days respects 90-day horizon', () {
      final start = DateTime(2026, 1, 1);
      final rule = RecurrenceRule(
        freq: RecurrenceFreq.everyNDays,
        interval: 30,
        until: DateTime(2026, 12, 31),
      );
      final starts = generateRecurrenceStarts(start: start, rule: rule);
      // 0,30,60,90 — day 90 is start+90, still within horizon end == start+90 inclusive?
      // next after 90 would be 120 > horizonEnd; 90 == horizonEnd is OK if not after.
      expect(starts.map((d) => d.day), [1, 31, 2, 1]); // Jan1, Jan31, Mar2, Apr1
      expect(starts.length, 4);
      expect(starts.last.isAfter(start.add(const Duration(days: 90))), isFalse);
    });
  });

  group('SaveAppointmentUseCase recurrence', () {
    late AppDatabase db;
    late FakeReminderScheduler scheduler;
    late SaveAppointmentUseCase useCase;

    setUp(() async {
      db = await openTestDatabase();
      scheduler = FakeReminderScheduler();
      useCase = SaveAppointmentUseCase(AppointmentsRepositoryImpl(db), scheduler);
    });

    tearDown(() async {
      await db.close();
    });

    Future<({int ownerId, int patientId})> seedPatient() async {
      final now = DateTime.now().toUtc();
      final species = await (db.select(
        db.species,
      )..where((t) => t.nameAr.equals('كلب'))).getSingle();
      final ownerId = await db
          .into(db.owners)
          .insert(
            OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)),
          );
      final patientId = await db
          .into(db.patients)
          .insert(
            PatientsCompanion.insert(
              ownerId: ownerId,
              speciesId: species.id,
              name: 'ريكس',
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return (ownerId: ownerId, patientId: patientId);
    }

    test('save with weekly recurrence creates independent rows and reminders', () async {
      final seeded = await seedPatient();
      // Far-future so reminder fireAts are not skipped as past.
      final start = DateTime.now().add(const Duration(days: 10));
      start.copyWith(hour: 10, minute: 0, second: 0, millisecond: 0);
      final startAt = DateTime(start.year, start.month, start.day, 10);
      final until = startAt.add(const Duration(days: 21));
      final rule = RecurrenceRule(
        freq: RecurrenceFreq.weekly,
        interval: 1,
        until: until,
      ).toJsonString();

      final result = await useCase(
        SaveAppointmentParams(
          patientId: seeded.patientId,
          ownerId: seeded.ownerId,
          startAt: startAt,
          endAt: startAt.add(const Duration(minutes: 30)),
          title: 'فحص دوري',
          recurrenceRule: rule,
        ),
      );

      expect(result, isA<Success<SaveAppointmentResult>>());
      final saved = result.valueOrNull!;
      expect(saved.createdIds.length, 4); // weeks 0,1,2,3 within 21 days

      final rows = await (db.select(
        db.appointments,
      )..orderBy([(t) => OrderingTerm.asc(t.startAt)])).get();
      expect(rows, hasLength(4));
      expect(rows.first.recurrenceRule, isNotNull);
      expect(rows.skip(1).every((r) => r.recurrenceRule == null), isTrue);

      final reminders = await (db.select(
        db.reminders,
      )..where((t) => t.kind.equalsValue(ReminderKind.appointment))).get();
      expect(reminders, isNotEmpty);
      expect(scheduler.rebuildCalls, 1);

      // Default checkup duration key still seeded.
      final durations = await SettingsRepositoryImpl(db).getAppointmentDurations();
      expect(durations.valueOrNull![AppointmentType.checkup], 30);
    });
  });
}
