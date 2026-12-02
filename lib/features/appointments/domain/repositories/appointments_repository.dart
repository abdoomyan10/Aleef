import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/result.dart';

class ListAppointmentsParams {
  const ListAppointmentsParams({this.rangeStart, this.rangeEnd, this.today = false});

  /// Inclusive range start (ignored when [today] is true).
  final DateTime? rangeStart;

  /// Exclusive range end (ignored when [today] is true).
  final DateTime? rangeEnd;

  /// When true, lists appointments for the local calendar day.
  final bool today;
}

class SaveAppointmentParams {
  const SaveAppointmentParams({
    this.id,
    required this.patientId,
    required this.ownerId,
    required this.startAt,
    this.endAt,
    required this.title,
    this.notes,
    this.type = AppointmentType.checkup,
    this.status = AppointmentStatus.scheduled,
    this.recurrenceRule,
    this.locationId,
    this.overrideConflict = false,
  });

  final int? id;
  final int patientId;
  final int ownerId;
  final DateTime startAt;
  final DateTime? endAt;
  final String title;
  final String? notes;
  final AppointmentType type;
  final AppointmentStatus status;

  /// JSON recurrence rule; when set on create, materialises independent rows.
  final String? recurrenceRule;
  final int? locationId;

  /// Allow saving despite conflict when [AppointmentConflictResult.canOverride] is true.
  final bool overrideConflict;
}

class SaveAppointmentResult {
  const SaveAppointmentResult({required this.appointment, required this.createdIds});

  final Appointment appointment;

  /// All appointment ids written by this save (primary + recurrence siblings).
  final List<int> createdIds;
}

class CheckAppointmentConflictParams {
  const CheckAppointmentConflictParams({
    this.excludeId,
    required this.startAt,
    required this.endAt,
    required this.type,
  });

  final int? excludeId;
  final DateTime startAt;
  final DateTime endAt;
  final AppointmentType type;
}

class AppointmentConflictResult {
  const AppointmentConflictResult({
    required this.hasConflict,
    required this.canOverride,
    this.conflicting = const [],
  });

  final bool hasConflict;

  /// True when the candidate type is [AppointmentType.emergency].
  final bool canOverride;
  final List<Appointment> conflicting;
}

class MarkAppointmentAttendedResult {
  const MarkAppointmentAttendedResult({required this.appointment, required this.visitId});

  final Appointment appointment;
  final int visitId;
}

abstract class AppointmentsRepository {
  Future<Result<List<Appointment>>> listAppointments(ListAppointmentsParams params);
  Future<Result<Appointment>> getAppointment(int id);
  Future<Result<SaveAppointmentResult>> saveAppointment(SaveAppointmentParams params);
  Future<Result<AppointmentConflictResult>> checkConflict(CheckAppointmentConflictParams params);
  Future<Result<Appointment>> cancelAppointment(int id);
  Future<Result<MarkAppointmentAttendedResult>> markAttended(int id);
}
