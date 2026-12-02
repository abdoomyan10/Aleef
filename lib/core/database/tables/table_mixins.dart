import 'package:drift/drift.dart';

/// Shared timestamp columns for all tables.
mixin Timestamps on Table {
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Soft-delete column for medical and financial entities.
mixin SoftDelete on Table {
  DateTimeColumn get deletedAt => dateTime().nullable()();
}
