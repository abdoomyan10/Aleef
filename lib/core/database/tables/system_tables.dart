import 'package:drift/drift.dart';

import 'app_enums.dart';
import 'table_mixins.dart';

@TableIndex(
  name: 'uq_reminders_kind_source_fire',
  columns: {#kind, #sourceType, #sourceId, #fireAt},
  unique: true,
)
class Reminders extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<ReminderKind>()();
  TextColumn get sourceType => textEnum<ReminderSourceType>()();
  IntColumn get sourceId => integer()();
  DateTimeColumn get fireAt => dateTime()();
  TextColumn get title => text()();
  TextColumn get body => text().nullable()();
  TextColumn get status => textEnum<ReminderStatus>().withDefault(const Constant('pending'))();
}

class BackupsLog extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get path => text().nullable()();
  BoolColumn get success => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
}
