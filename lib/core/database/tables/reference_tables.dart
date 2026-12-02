import 'package:drift/drift.dart';

import 'table_mixins.dart';

// SpeciesRow via @DataClassName below.

class Currencies extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().withLength(min: 3, max: 3)();
  TextColumn get nameAr => text()();
  IntColumn get decimalPlaces => integer().withDefault(const Constant(2))();
  BoolColumn get isBase => boolean().withDefault(const Constant(false))();
}

@TableIndex(
  name: 'uq_exchange_rates_currency_effective',
  columns: {#currencyId, #effectiveAt},
  unique: true,
)
class ExchangeRates extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get currencyId => integer().references(Currencies, #id)();

  /// Units of this currency per 1 USD, scaled by ×10⁴.
  IntColumn get unitsPerUsdE4 => integer()();
  DateTimeColumn get effectiveAt => dateTime()();
}

@DataClassName('SpeciesRow')
class Species extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
  BoolColumn get isEquine => boolean().withDefault(const Constant(false))();
}

class Breeds extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get speciesId => integer().references(Species, #id)();
  TextColumn get nameAr => text()();
}

class Settings extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
}
