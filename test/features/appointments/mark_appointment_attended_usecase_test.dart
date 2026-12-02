import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/appointments/data/repositories/appointments_repository_impl.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeReminderScheduler scheduler;
  late SaveAppointmentUseCase saveUseCase;
  late MarkAppointmentAttendedUseCase markUseCase;

  setUp(() async {
    db = await openTestDatabase();
    scheduler = FakeReminderScheduler();
    final repo = AppointmentsRepositoryImpl(db);
    saveUseCase = SaveAppointmentUseCase(repo, scheduler);
    markUseCase = MarkAppointmentAttendedUseCase(repo, scheduler);
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int ownerId, int patientId})> seedPatient({bool equine = false}) async {
    final now = DateTime.now().toUtc();
    final species = await (db.select(
      db.species,
    )..where((t) => t.nameAr.equals(equine ? 'حصان' : 'كلب'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final patientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: species.id,
            name: equine ? 'صقر' : 'ريكس',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return (ownerId: ownerId, patientId: patientId);
  }

  test('mark attended creates visit with appointment_id (clinic)', () async {
    final seeded = await seedPatient();
    final startAt = DateTime.now().add(const Duration(days: 2));
    final start = DateTime(startAt.year, startAt.month, startAt.day, 11);

    final saved = await saveUseCase(
      SaveAppointmentParams(
        patientId: seeded.patientId,
        ownerId: seeded.ownerId,
        startAt: start,
        endAt: start.add(const Duration(minutes: 30)),
        title: 'فحص',
      ),
    );
    expect(saved.isSuccess, isTrue);
    final apptId = saved.valueOrNull!.appointment.id;

    final result = await markUseCase(MarkAppointmentAttendedParams(apptId));
    expect(result, isA<Success<MarkAppointmentAttendedResult>>());
    final marked = result.valueOrNull!;
    expect(marked.appointment.status, AppointmentStatus.attended);
    expect(marked.visitId, greaterThan(0));

    final visit = await (db.select(
      db.visits,
    )..where((t) => t.id.equals(marked.visitId))).getSingle();
    expect(visit.appointmentId, apptId);
    expect(visit.kind, VisitKind.clinic);
    expect(visit.patientId, seeded.patientId);
    expect(scheduler.rebuildCalls, 2);
  });

  test('mark attended with location creates field visit for equine', () async {
    final seeded = await seedPatient(equine: true);
    final now = DateTime.now().toUtc();
    final locationId = await db
        .into(db.locations)
        .insert(
          LocationsCompanion.insert(name: 'الإسطبل', createdAt: Value(now), updatedAt: Value(now)),
        );

    final startAt = DateTime.now().add(const Duration(days: 3));
    final start = DateTime(startAt.year, startAt.month, startAt.day, 9);

    final saved = await saveUseCase(
      SaveAppointmentParams(
        patientId: seeded.patientId,
        ownerId: seeded.ownerId,
        startAt: start,
        endAt: start.add(const Duration(minutes: 45)),
        title: 'زيارة ميدانية',
        locationId: locationId,
      ),
    );
    expect(saved.isSuccess, isTrue);

    final result = await markUseCase(
      MarkAppointmentAttendedParams(saved.valueOrNull!.appointment.id),
    );
    expect(result.isSuccess, isTrue);
    final visit = await (db.select(
      db.visits,
    )..where((t) => t.id.equals(result.valueOrNull!.visitId))).getSingle();
    expect(visit.kind, VisitKind.field);
    expect(visit.appointmentId, saved.valueOrNull!.appointment.id);
    expect(visit.locationId, locationId);
  });
}
