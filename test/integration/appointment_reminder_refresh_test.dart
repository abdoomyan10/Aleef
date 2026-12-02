import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/features/appointments/data/repositories/appointments_repository_impl.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';

import 'helpers/fake_reminder_scheduler.dart';
import 'helpers/integration_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SaveAppointmentUseCase save;

  setUp(() async {
    db = await openMemoryDb();
    save = SaveAppointmentUseCase(AppointmentsRepositoryImpl(db), FakeReminderScheduler());
  });

  tearDown(() => db.close());

  test('editing appointment replaces pending reminders for same source', () async {
    final now = DateTime.now().toUtc();
    final species = await (db.select(db.species)..where((t) => t.nameAr.equals('قط'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final patientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: species.id,
            name: 'مشمش',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final day1 = DateTime.now().add(const Duration(days: 5));
    final start1 = DateTime(day1.year, day1.month, day1.day, 10);
    final created = await save(
      SaveAppointmentParams(
        patientId: patientId,
        ownerId: ownerId,
        startAt: start1,
        endAt: start1.add(const Duration(minutes: 30)),
        title: 'فحص',
      ),
    );
    expect(created.isSuccess, isTrue);
    final apptId = created.valueOrNull!.appointment.id;

    final before =
        await (db.select(db.reminders)..where(
              (t) =>
                  t.sourceType.equalsValue(ReminderSourceType.appointment) &
                  t.sourceId.equals(apptId) &
                  t.status.equalsValue(ReminderStatus.pending),
            ))
            .get();
    expect(before, isNotEmpty);
    final oldFireAts = before.map((r) => r.fireAt).toSet();

    final day2 = DateTime.now().add(const Duration(days: 12));
    final start2 = DateTime(day2.year, day2.month, day2.day, 15);
    final updated = await save(
      SaveAppointmentParams(
        id: apptId,
        patientId: patientId,
        ownerId: ownerId,
        startAt: start2,
        endAt: start2.add(const Duration(minutes: 30)),
        title: 'فحص معدّل',
      ),
    );
    expect(updated.isSuccess, isTrue);

    final after =
        await (db.select(db.reminders)..where(
              (t) =>
                  t.sourceType.equalsValue(ReminderSourceType.appointment) &
                  t.sourceId.equals(apptId) &
                  t.status.equalsValue(ReminderStatus.pending),
            ))
            .get();
    expect(after, isNotEmpty);
    final newFireAts = after.map((r) => r.fireAt).toSet();
    expect(oldFireAts.intersection(newFireAts), isEmpty);

    final leftoverOld =
        await (db.select(db.reminders)..where(
              (t) =>
                  t.sourceId.equals(apptId) &
                  t.status.equalsValue(ReminderStatus.pending) &
                  t.fireAt.isIn(oldFireAts.toList()),
            ))
            .get();
    expect(leftoverOld, isEmpty);
  });
}
