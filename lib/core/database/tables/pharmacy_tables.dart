import 'package:drift/drift.dart';

import 'app_enums.dart';
import 'clinic_tables.dart';
import 'people_tables.dart';
import 'reference_tables.dart';
import 'table_mixins.dart';

class Suppliers extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class Products extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
  TextColumn get sku => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get baseUnit => text().withDefault(const Constant('unit'))();

  /// Pack size in scaled quantity units (×100).
  IntColumn get packSize => integer().nullable()();
  IntColumn get sellPriceMinor => integer().withDefault(const Constant(0))();
  IntColumn get sellCurrencyId => integer().nullable().references(Currencies, #id)();
  IntColumn get reorderLevelQty => integer().withDefault(const Constant(0))();
  IntColumn get withdrawalPeriodDays => integer().nullable()();
  BoolColumn get requiresPrescription => boolean().withDefault(const Constant(false))();
  BoolColumn get isVaccine => boolean().withDefault(const Constant(false))();

  /// Optional dose reference entered by the veterinarian (mg per kg).
  RealColumn get doseMgPerKg => real().nullable()();

  /// Optional concentration for liquid dose calc (mg per ml).
  RealColumn get concentrationMgPerMl => real().nullable()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('StockBatch')
@TableIndex(name: 'idx_stock_batches_product_expiry', columns: {#productId, #expiryDate})
class StockBatches extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get supplierId => integer().nullable().references(Suppliers, #id)();
  TextColumn get lotNumber => text().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();

  /// Remaining qty ×100.
  IntColumn get qtyRemaining => integer()();
  IntColumn get costMinor => integer()();
  IntColumn get costCurrencyId => integer().references(Currencies, #id)();
  IntColumn get costRateE4 => integer()();
  DateTimeColumn get receivedAt => dateTime()();
}

class StockMovements extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get batchId => integer().references(StockBatches, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get type => textEnum<StockMovementType>()();

  /// Signed delta ×100: positive = in, negative = out.
  IntColumn get qtyDelta => integer()();
  TextColumn get refType => text().nullable()();
  IntColumn get refId => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

class Prescriptions extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get visitId => integer().nullable().references(Visits, #id)();
  IntColumn get patientId => integer().references(Patients, #id)();
  DateTimeColumn get prescribedAt => dateTime()();
  TextColumn get notes => text().nullable()();
}

class PrescriptionItems extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get prescriptionId => integer().references(Prescriptions, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get qty => integer()();
  TextColumn get dosage => text().nullable()();
  TextColumn get durationText => text().nullable()();
  TextColumn get instructions => text().nullable()();
}

class PrescriptionTemplates extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
  TextColumn get notes => text().nullable()();
}

class PrescriptionTemplateItems extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer().references(PrescriptionTemplates, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get productNameHint => text().nullable()();
  TextColumn get dosage => text().nullable()();
  TextColumn get durationText => text().nullable()();
  TextColumn get instructions => text().nullable()();
  IntColumn get qty => integer().withDefault(const Constant(100))();
}
