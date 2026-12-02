import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../settings/data/repositories/settings_repository_impl.dart';
import '../../../visits/domain/visit_kind_policy.dart';
import '../../domain/recurrence.dart';
import '../../domain/repositories/appointments_repository.dart';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  AppointmentsRepositoryImpl(this._db);

  final AppDatabase _db;

  static const _morningDigestKey = 'morning_digest_hour';

  @override
  Future<Result<List<Appointment>>> listAppointments(ListAppointmentsParams params) async {
    try {
      final (start, end) = _resolveRange(params);
      final rows =
          await (_db.select(_db.appointments)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
              .get();
      final filtered = rows.where((a) {
        final aEnd = a.endAt ?? a.startAt;
        // Overlap with [start, end): start < aEnd && a.startAt < end
        return start.isBefore(aEnd) && a.startAt.isBefore(end);
      }).toList();
      return Success(filtered);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Appointment>> getAppointment(int id) async {
    try {
      final row = await (_db.select(
        _db.appointments,
      )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
      if (row == null) {
        return const Err(NotFoundFailure(message: 'الموعد غير موجود'));
      }
      return Success(row);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AppointmentConflictResult>> checkConflict(
    CheckAppointmentConflictParams params,
  ) async {
    try {
      final conflicting = await _findConflicts(
        excludeId: params.excludeId,
        startAt: params.startAt,
        endAt: params.endAt,
      );
      final hasConflict = conflicting.isNotEmpty;
      return Success(
        AppointmentConflictResult(
          hasConflict: hasConflict,
          canOverride: params.type == AppointmentType.emergency,
          conflicting: conflicting,
        ),
      );
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<SaveAppointmentResult>> saveAppointment(SaveAppointmentParams params) async {
    try {
      final result = await _db.transaction(() async {
        if (params.title.trim().isEmpty) {
          throw AppException('عنوان الموعد مطلوب', code: 'validation');
        }

        await _assertPatientOwner(params.patientId, params.ownerId);
        await _assertFieldLocationAllowed(params.patientId, params.locationId);

        final durations = await _loadDurations();
        final durationMin =
            durations[params.type] ?? SettingsRepositoryImpl.defaultDurations[params.type]!;
        final endAt = params.endAt ?? params.startAt.add(Duration(minutes: durationMin));
        if (!endAt.isAfter(params.startAt)) {
          throw AppException('وقت النهاية يجب أن يكون بعد البداية', code: 'validation');
        }

        final conflict = await _findConflicts(
          excludeId: params.id,
          startAt: params.startAt,
          endAt: endAt,
        );
        if (conflict.isNotEmpty) {
          final canOverride = params.type == AppointmentType.emergency;
          if (!(params.overrideConflict && canOverride)) {
            throw AppException('يوجد تعارض في الموعد', code: 'conflict');
          }
        }

        final now = DateTime.now().toUtc();
        final isCompleted = params.status == AppointmentStatus.completed;
        final createdIds = <int>[];

        late final int primaryId;
        if (params.id == null) {
          RecurrenceRule? rule;
          if (params.recurrenceRule != null && params.recurrenceRule!.trim().isNotEmpty) {
            try {
              rule = RecurrenceRule.parse(params.recurrenceRule!);
            } on FormatException catch (e) {
              throw AppException('قاعدة التكرار غير صالحة: ${e.message}', code: 'validation');
            }
          }

          final starts = rule == null
              ? <DateTime>[params.startAt]
              : generateRecurrenceStarts(start: params.startAt, rule: rule);
          final slot = endAt.difference(params.startAt);

          for (var i = 0; i < starts.length; i++) {
            final start = starts[i];
            final end = start.add(slot);
            // Skip conflict for siblings in the same series after the first was accepted;
            // still check against existing DB rows (exclude none for first).
            if (i > 0) {
              final sibConflict = await _findConflicts(startAt: start, endAt: end);
              if (sibConflict.isNotEmpty) {
                final canOverride = params.type == AppointmentType.emergency;
                if (!(params.overrideConflict && canOverride)) {
                  throw AppException('يوجد تعارض في الموعد المتكرر', code: 'conflict');
                }
              }
            }

            final id = await _db
                .into(_db.appointments)
                .insert(
                  AppointmentsCompanion.insert(
                    patientId: params.patientId,
                    ownerId: params.ownerId,
                    startAt: start,
                    endAt: Value(end),
                    title: params.title.trim(),
                    notes: Value(params.notes?.trim()),
                    isCompleted: Value(isCompleted),
                    type: Value(params.type),
                    status: Value(params.status),
                    // Keep rule only on the seed occurrence.
                    recurrenceRule: Value(i == 0 ? params.recurrenceRule : null),
                    locationId: Value(params.locationId),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                  ),
                );
            createdIds.add(id);
          }
          primaryId = createdIds.first;
        } else {
          primaryId = params.id!;
          final n =
              await (_db.update(
                _db.appointments,
              )..where((t) => t.id.equals(primaryId) & t.deletedAt.isNull())).write(
                AppointmentsCompanion(
                  patientId: Value(params.patientId),
                  ownerId: Value(params.ownerId),
                  startAt: Value(params.startAt),
                  endAt: Value(endAt),
                  title: Value(params.title.trim()),
                  notes: Value(params.notes?.trim()),
                  isCompleted: Value(isCompleted),
                  type: Value(params.type),
                  status: Value(params.status),
                  recurrenceRule: Value(params.recurrenceRule),
                  locationId: Value(params.locationId),
                  updatedAt: Value(now),
                ),
              );
          if (n == 0) throw NotFoundException('الموعد غير موجود');
          createdIds.add(primaryId);
        }

        await _refreshAppointmentReminders(createdIds);
        final appointment = await (_db.select(
          _db.appointments,
        )..where((t) => t.id.equals(primaryId))).getSingle();
        return SaveAppointmentResult(appointment: appointment, createdIds: createdIds);
      });
      return Success(result);
    } on AppException catch (e) {
      if (e.code == 'conflict') {
        return Err(ConflictFailure(message: e.message, code: e.code));
      }
      if (e.code == 'not_found') {
        return Err(NotFoundFailure(message: e.message, code: e.code));
      }
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Appointment>> cancelAppointment(int id) async {
    try {
      final result = await _db.transaction(() async {
        final now = DateTime.now().toUtc();
        final n =
            await (_db.update(
              _db.appointments,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              AppointmentsCompanion(
                status: const Value(AppointmentStatus.cancelled),
                isCompleted: const Value(false),
                updatedAt: Value(now),
              ),
            );
        if (n == 0) throw NotFoundException('الموعد غير موجود');
        await _deletePendingAppointmentReminders([id]);
        return await (_db.select(_db.appointments)..where((t) => t.id.equals(id))).getSingle();
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<MarkAppointmentAttendedResult>> markAttended(int id) async {
    try {
      final result = await _db.transaction(() async {
        final appointment = await (_db.select(
          _db.appointments,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
        if (appointment == null) throw NotFoundException('الموعد غير موجود');

        final kind = appointment.locationId != null ? VisitKind.field : VisitKind.clinic;
        if (kind == VisitKind.field) {
          await _assertFieldLocationAllowed(appointment.patientId, appointment.locationId);
        }

        final now = DateTime.now().toUtc();
        await (_db.update(_db.appointments)..where((t) => t.id.equals(id))).write(
          AppointmentsCompanion(
            status: const Value(AppointmentStatus.attended),
            updatedAt: Value(now),
          ),
        );

        final visitId = await _db
            .into(_db.visits)
            .insert(
              VisitsCompanion.insert(
                patientId: appointment.patientId,
                ownerId: appointment.ownerId,
                appointmentId: Value(id),
                kind: kind,
                visitedAt: appointment.startAt,
                locationId: Value(appointment.locationId),
                notes: Value(appointment.notes),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        await _deletePendingAppointmentReminders([id]);

        final updated = await (_db.select(
          _db.appointments,
        )..where((t) => t.id.equals(id))).getSingle();
        return MarkAppointmentAttendedResult(appointment: updated, visitId: visitId);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  (DateTime, DateTime) _resolveRange(ListAppointmentsParams params) {
    if (params.today) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = start.add(const Duration(days: 1));
      return (start, end);
    }
    final start = params.rangeStart;
    final end = params.rangeEnd;
    if (start == null || end == null) {
      throw AppException('يجب تحديد نطاق التواريخ أو اليوم', code: 'validation');
    }
    return (start, end);
  }

  Future<List<Appointment>> _findConflicts({
    int? excludeId,
    required DateTime startAt,
    required DateTime endAt,
  }) async {
    final rows = await (_db.select(_db.appointments)..where((t) => t.deletedAt.isNull())).get();
    return [
      for (final a in rows)
        if (a.status != AppointmentStatus.cancelled)
          if (excludeId == null || a.id != excludeId)
            if (_overlaps(startAt, endAt, a.startAt, a.endAt ?? a.startAt)) a,
    ];
  }

  /// Half-open overlap: touching edges (end == other.start) is allowed.
  bool _overlaps(DateTime aStart, DateTime aEnd, DateTime bStart, DateTime bEnd) {
    return aStart.isBefore(bEnd) && bStart.isBefore(aEnd);
  }

  Future<void> _assertPatientOwner(int patientId, int ownerId) async {
    final patient = await (_db.select(
      _db.patients,
    )..where((t) => t.id.equals(patientId) & t.deletedAt.isNull())).getSingleOrNull();
    if (patient == null) throw NotFoundException('المريض غير موجود');
    if (patient.ownerId != ownerId) {
      throw AppException('المريض لا يتبع هذا المالك', code: 'validation');
    }
  }

  Future<void> _assertFieldLocationAllowed(int patientId, int? locationId) async {
    if (locationId == null) return;
    final patient = await (_db.select(
      _db.patients,
    )..where((t) => t.id.equals(patientId) & t.deletedAt.isNull())).getSingleOrNull();
    if (patient == null) throw NotFoundException('المريض غير موجود');
    final species = await (_db.select(
      _db.species,
    )..where((t) => t.id.equals(patient.speciesId))).getSingle();
    if (!VisitKindPolicy.allowsFieldVisit(species.isEquine)) {
      throw AppException('الزيارات الميدانية مسموحة للخيول فقط', code: 'validation');
    }
  }

  Future<Map<AppointmentType, int>> _loadDurations() async {
    final out = Map<AppointmentType, int>.from(SettingsRepositoryImpl.defaultDurations);
    for (final entry in SettingsRepositoryImpl.durationKeys.entries) {
      final row = await (_db.select(
        _db.settings,
      )..where((t) => t.key.equals(entry.value))).getSingleOrNull();
      final parsed = int.tryParse(row?.value ?? '');
      if (parsed != null) out[entry.key] = parsed;
    }
    return out;
  }

  Future<int> _morningDigestHour() async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(_morningDigestKey))).getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 7;
  }

  Future<void> _refreshAppointmentReminders(List<int> appointmentIds) async {
    if (appointmentIds.isEmpty) return;
    await _deletePendingAppointmentReminders(appointmentIds);

    final digestHour = await _morningDigestHour();
    final now = DateTime.now().toUtc();
    final wallNow = DateTime.now();

    final rows = await (_db.select(
      _db.appointments,
    )..where((t) => t.id.isIn(appointmentIds) & t.deletedAt.isNull())).get();

    for (final a in rows) {
      if (a.status == AppointmentStatus.cancelled) continue;

      final candidates = <DateTime>[
        a.startAt.subtract(const Duration(hours: 1)),
        a.startAt.subtract(const Duration(days: 1)),
        DateTime(a.startAt.year, a.startAt.month, a.startAt.day, digestHour),
      ];

      // Deduplicate identical fireAts (e.g. digest coincides with day-before).
      final seen = <DateTime>{};
      for (final fireAt in candidates) {
        if (!fireAt.isAfter(wallNow)) continue;
        if (!seen.add(fireAt)) continue;
        await _db
            .into(_db.reminders)
            .insert(
              RemindersCompanion.insert(
                kind: ReminderKind.appointment,
                sourceType: ReminderSourceType.appointment,
                sourceId: a.id,
                fireAt: fireAt,
                title: 'موعد: ${a.title}',
                body: Value(_reminderBody(a, fireAt)),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      }
    }
  }

  String _reminderBody(Appointment a, DateTime fireAt) {
    final start = a.startAt;
    final isDigest =
        fireAt.year == start.year &&
        fireAt.month == start.month &&
        fireAt.day == start.day &&
        fireAt.hour != start.subtract(const Duration(hours: 1)).hour;
    if (isDigest) {
      return 'موجز صباحي — موعد اليوم الساعة ${_fmtTime(start)}';
    }
    return 'تذكير بالموعد في ${_fmtTime(start)}';
  }

  String _fmtTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _deletePendingAppointmentReminders(List<int> appointmentIds) async {
    await (_db.delete(_db.reminders)..where(
          (t) =>
              t.kind.equalsValue(ReminderKind.appointment) &
              t.sourceType.equalsValue(ReminderSourceType.appointment) &
              t.sourceId.isIn(appointmentIds) &
              t.status.equalsValue(ReminderStatus.pending),
        ))
        .go();
  }
}
