import 'package:drift/drift.dart';

import 'app_enums.dart';
import 'reference_tables.dart';
import 'table_mixins.dart';

class Owners extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get phoneAlt => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class Locations extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
}

class Patients extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ownerId => integer().references(Owners, #id)();
  IntColumn get speciesId => integer().references(Species, #id)();
  IntColumn get breedId => integer().nullable().references(Breeds, #id)();
  TextColumn get name => text()();
  TextColumn get sex => text().nullable()();
  DateTimeColumn get birthDate => dateTime().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get microchip => text().nullable()();
  TextColumn get notes => text().nullable()();
  // Equine-only fields (nullable)
  TextColumn get passportNo => text().nullable()();
  TextColumn get usage => textEnum<HorseUsage>().nullable()();
  IntColumn get locationId => integer().nullable().references(Locations, #id)();
}

class PatientAllergies extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();
  TextColumn get allergen => text()();
  TextColumn get reaction => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class PatientWeights extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patientId => integer().references(Patients, #id)();

  /// Weight in grams.
  IntColumn get weightGrams => integer()();
  DateTimeColumn get measuredAt => dateTime()();
  TextColumn get notes => text().nullable()();
}
