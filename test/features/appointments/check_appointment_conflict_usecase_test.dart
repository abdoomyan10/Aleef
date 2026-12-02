import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/appointments/data/repositories/appointments_repository_impl.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/check_appointment_conflict_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late CheckAppointmentConflictUseCase useCase;

  setUp(() async {
    db = await openTestDatabase();
    useCase = CheckAppointmentConflictUseCase(AppointmentsRepositoryImpl(db));
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int ownerId, int patientId})> seedPatient() async {
    final now = DateTime.now().toUtc();
    final species = await (db.select(db.species)..where((t) => t.nameAr.equals('كلب'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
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

  Future<int> insertAppt({
    required int ownerId,
    required int patientId,
    required DateTime start,
    required DateTime end,
    AppointmentStatus status = AppointmentStatus.scheduled,
    AppointmentType type = AppointmentType.checkup,
  }) {
    final now = DateTime.now().toUtc();
    return db
        .into(db.appointments)
        .insert(
          AppointmentsCompanion.insert(
            patientId: patientId,
            ownerId: ownerId,
            startAt: start,
            endAt: Value(end),
            title: 'موعد',
            status: Value(status),
            type: Value(type),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  test('adjacent intervals are allowed', () async {
    final seeded = await seedPatient();
    final day = DateTime(2026, 6, 1, 10);
    await insertAppt(
      ownerId: seeded.ownerId,
      patientId: seeded.patientId,
      start: day,
      end: day.add(const Duration(minutes: 30)),
    );

    final result = await useCase(
      CheckAppointmentConflictParams(
        startAt: day.add(const Duration(minutes: 30)),
        endAt: day.add(const Duration(minutes: 60)),
        type: AppointmentType.checkup,
      ),
    );

    expect(result, isA<Success<AppointmentConflictResult>>());
    expect(result.valueOrNull!.hasConflict, isFalse);
  });

  test('overlapping intervals conflict', () async {
    final seeded = await seedPatient();
    final day = DateTime(2026, 6, 1, 10);
    await insertAppt(
      ownerId: seeded.ownerId,
      patientId: seeded.patientId,
      start: day,
      end: day.add(const Duration(minutes: 30)),
    );

    final result = await useCase(
      CheckAppointmentConflictParams(
        startAt: day.add(const Duration(minutes: 15)),
        endAt: day.add(const Duration(minutes: 45)),
        type: AppointmentType.checkup,
      ),
    );

    expect(result.valueOrNull!.hasConflict, isTrue);
    expect(result.valueOrNull!.canOverride, isFalse);
    expect(result.valueOrNull!.conflicting, hasLength(1));
  });

  test('emergency conflict can be overridden', () async {
    final seeded = await seedPatient();
    final day = DateTime(2026, 6, 1, 10);
    await insertAppt(
      ownerId: seeded.ownerId,
      patientId: seeded.patientId,
      start: day,
      end: day.add(const Duration(minutes: 30)),
    );

    final result = await useCase(
      CheckAppointmentConflictParams(
        startAt: day.add(const Duration(minutes: 10)),
        endAt: day.add(const Duration(minutes: 40)),
        type: AppointmentType.emergency,
      ),
    );

    expect(result.valueOrNull!.hasConflict, isTrue);
    expect(result.valueOrNull!.canOverride, isTrue);
  });

  test('cancelled appointments are ignored', () async {
    final seeded = await seedPatient();
    final day = DateTime(2026, 6, 1, 10);
    await insertAppt(
      ownerId: seeded.ownerId,
      patientId: seeded.patientId,
      start: day,
      end: day.add(const Duration(minutes: 30)),
      status: AppointmentStatus.cancelled,
    );

    final result = await useCase(
      CheckAppointmentConflictParams(
        startAt: day,
        endAt: day.add(const Duration(minutes: 30)),
        type: AppointmentType.checkup,
      ),
    );

    expect(result.valueOrNull!.hasConflict, isFalse);
  });
}
