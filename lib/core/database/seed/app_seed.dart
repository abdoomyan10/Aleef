import 'package:drift/drift.dart';

import '../app_database.dart';

/// Seeds reference data on first create.
Future<void> seedDatabase(AppDatabase db) async {
  final now = DateTime.now().toUtc();

  final usdId = await db
      .into(db.currencies)
      .insert(
        CurrenciesCompanion.insert(
          code: 'USD',
          nameAr: 'دولار أمريكي',
          decimalPlaces: const Value(2),
          isBase: const Value(true),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

  await db
      .into(db.currencies)
      .insert(
        CurrenciesCompanion.insert(
          code: 'SYP',
          nameAr: 'ليرة سورية',
          decimalPlaces: const Value(0),
          isBase: const Value(false),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

  // 1 USD = 1 USD → rate e4 = 10000
  await db
      .into(db.exchangeRates)
      .insert(
        ExchangeRatesCompanion.insert(
          currencyId: usdId,
          unitsPerUsdE4: 10000,
          effectiveAt: now,
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

  final catId = await db
      .into(db.species)
      .insert(
        SpeciesCompanion.insert(
          nameAr: 'قط',
          isEquine: const Value(false),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
  final dogId = await db
      .into(db.species)
      .insert(
        SpeciesCompanion.insert(
          nameAr: 'كلب',
          isEquine: const Value(false),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
  final horseId = await db
      .into(db.species)
      .insert(
        SpeciesCompanion.insert(
          nameAr: 'حصان',
          isEquine: const Value(true),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

  Future<void> breed(int speciesId, String name) async {
    await db
        .into(db.breeds)
        .insert(
          BreedsCompanion.insert(
            speciesId: speciesId,
            nameAr: name,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  await breed(catId, 'شيرازي');
  await breed(catId, 'سيامي');
  await breed(catId, 'بلدي');
  await breed(dogId, 'جيرمن شيبرد');
  await breed(dogId, 'هاسكي');
  await breed(dogId, 'بلدي');
  await breed(horseId, 'عربي أصيل');
  await breed(horseId, 'إنجليزي');
  await breed(horseId, 'خليط');

  Future<int> vaccine(String name) {
    return db
        .into(db.vaccines)
        .insert(
          VaccinesCompanion.insert(nameAr: name, createdAt: Value(now), updatedAt: Value(now)),
        );
  }

  final rabies = await vaccine('داء الكلب');
  final multiCat = await vaccine('لقاح ثلاثي للقطط');
  final multiDog = await vaccine('لقاح سداسي للكلاب');
  final tetanus = await vaccine('تيتانوس للخيول');
  final flu = await vaccine('إنفلونزا الخيول');

  Future<void> rule({
    required int vaccineId,
    required int speciesId,
    required int intervalDays,
    int doseNumber = 1,
  }) async {
    await db
        .into(db.vaccineScheduleRules)
        .insert(
          VaccineScheduleRulesCompanion.insert(
            vaccineId: vaccineId,
            speciesId: speciesId,
            intervalDays: intervalDays,
            doseNumber: Value(doseNumber),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  await rule(vaccineId: rabies, speciesId: catId, intervalDays: 365);
  await rule(vaccineId: rabies, speciesId: dogId, intervalDays: 365);
  await rule(vaccineId: multiCat, speciesId: catId, intervalDays: 365);
  await rule(vaccineId: multiDog, speciesId: dogId, intervalDays: 365);
  await rule(vaccineId: tetanus, speciesId: horseId, intervalDays: 365);
  await rule(vaccineId: flu, speciesId: horseId, intervalDays: 180);

  const expenseNames = ['إيجار', 'أدوية ومستلزمات', 'رواتب', 'مرافق (كهرباء/ماء)', 'صيانة', 'أخرى'];
  for (final name in expenseNames) {
    await db
        .into(db.expenseCategories)
        .insert(
          ExpenseCategoriesCompanion.insert(
            nameAr: name,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> setting(String key, String value) async {
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(
            key: key,
            value: value,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  await setting('clinic_name', 'عيادة أليف');
  await setting('appointment_duration_checkup_min', '30');
  await setting('appointment_duration_vaccine_min', '20');
  await setting('appointment_duration_surgery_min', '90');
  await setting('appointment_duration_follow_up_min', '20');
  await setting('appointment_duration_emergency_min', '45');
  await setting('morning_digest_hour', '7');
}
