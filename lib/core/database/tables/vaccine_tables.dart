import 'package:drift/drift.dart';

import 'clinic_tables.dart';
import 'people_tables.dart';
import 'pharmacy_tables.dart';
import 'reference_tables.dart';
import 'table_mixins.dart';

class Vaccines extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
  TextColumn get description => text().nullable()();
}

class VaccineScheduleRules extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vaccineId => integer().references(Vaccines, #id)();
  IntColumn get speciesId => integer().references(Species, #id)();
  IntColumn get intervalDays => integer()();
  IntColumn get doseNumber => integer().withDefault(const Constant(1))();
  TextColumn get notes => text().nullable()();
}

@TableIndex(name: 'idx_vaccination_records_next_due', columns: {#nextDueDate})
class VaccinationRecords extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();
  IntColumn get vaccineId => integer().references(Vaccines, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  IntColumn get visitId => integer().nullable().references(Visits, #id)();
  DateTimeColumn get givenAt => dateTime()();
  DateTimeColumn get nextDueDate => dateTime().nullable()();
  IntColumn get doseNumber => integer().withDefault(const Constant(1))();
  TextColumn get lotNumber => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class Dewormings extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  DateTimeColumn get givenAt => dateTime()();
  DateTimeColumn get nextDueDate => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}
