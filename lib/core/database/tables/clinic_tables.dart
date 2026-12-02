import 'package:drift/drift.dart';

import 'app_enums.dart';
import 'people_tables.dart';
import 'reference_tables.dart';
import 'table_mixins.dart';

@TableIndex(name: 'idx_appointments_start_at', columns: {#startAt})
class Appointments extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();
  IntColumn get ownerId => integer().references(Owners, #id)();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get type => textEnum<AppointmentType>().withDefault(const Constant('checkup'))();
  TextColumn get status => textEnum<AppointmentStatus>().withDefault(const Constant('scheduled'))();
  TextColumn get recurrenceRule => text().nullable()();
  IntColumn get locationId => integer().nullable().references(Locations, #id)();
}

class Visits extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();
  IntColumn get ownerId => integer().references(Owners, #id)();
  IntColumn get appointmentId => integer().nullable().references(Appointments, #id)();
  TextColumn get kind => textEnum<VisitKind>()();
  DateTimeColumn get visitedAt => dateTime()();
  TextColumn get chiefComplaint => text().nullable()();
  TextColumn get examination => text().nullable()();
  TextColumn get diagnosis => text().nullable()();
  TextColumn get treatment => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get locationId => integer().nullable().references(Locations, #id)();
  IntColumn get travelFeeMinor => integer().nullable()();
  IntColumn get travelFeeCurrencyId => integer().nullable().references(Currencies, #id)();
}

class VisitAttachments extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get visitId => integer().references(Visits, #id)();
  TextColumn get filePath => text()();
  TextColumn get mimeType => text().nullable()();
  TextColumn get caption => text().nullable()();
}
