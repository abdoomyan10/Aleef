import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  static const durationKeys = <AppointmentType, String>{
    AppointmentType.checkup: 'appointment_duration_checkup_min',
    AppointmentType.vaccine: 'appointment_duration_vaccine_min',
    AppointmentType.surgery: 'appointment_duration_surgery_min',
    AppointmentType.followUp: 'appointment_duration_follow_up_min',
    AppointmentType.emergency: 'appointment_duration_emergency_min',
  };

  static const defaultDurations = <AppointmentType, int>{
    AppointmentType.checkup: 30,
    AppointmentType.vaccine: 20,
    AppointmentType.surgery: 90,
    AppointmentType.followUp: 20,
    AppointmentType.emergency: 45,
  };

  @override
  Future<Result<String?>> getSetting(String key) async {
    try {
      final row = await (_db.select(
        _db.settings,
      )..where((t) => t.key.equals(key))).getSingleOrNull();
      return Success(row?.value);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> saveSetting(SaveSettingParams params) async {
    try {
      final key = params.key.trim();
      if (key.isEmpty) {
        throw AppException('مفتاح الإعداد مطلوب', code: 'validation');
      }
      final now = DateTime.now().toUtc();
      final existing = await (_db.select(
        _db.settings,
      )..where((t) => t.key.equals(key))).getSingleOrNull();
      if (existing == null) {
        await _db
            .into(_db.settings)
            .insert(
              SettingsCompanion.insert(
                key: key,
                value: params.value,
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        await (_db.update(_db.settings)..where((t) => t.id.equals(existing.id))).write(
          SettingsCompanion(value: Value(params.value), updatedAt: Value(now)),
        );
      }
      return const Success(true);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Map<AppointmentType, int>>> getAppointmentDurations() async {
    try {
      final out = <AppointmentType, int>{};
      for (final entry in durationKeys.entries) {
        final row = await (_db.select(
          _db.settings,
        )..where((t) => t.key.equals(entry.value))).getSingleOrNull();
        final parsed = int.tryParse(row?.value ?? '');
        out[entry.key] = parsed ?? defaultDurations[entry.key]!;
      }
      return Success(out);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }
}
