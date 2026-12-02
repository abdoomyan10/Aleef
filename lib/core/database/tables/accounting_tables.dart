import 'package:drift/drift.dart';

import 'app_enums.dart';
import 'clinic_tables.dart';
import 'people_tables.dart';
import 'pharmacy_tables.dart';
import 'reference_tables.dart';
import 'table_mixins.dart';

class Invoices extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ownerId => integer().references(Owners, #id)();
  IntColumn get visitId => integer().nullable().references(Visits, #id)();
  TextColumn get status => textEnum<InvoiceStatus>().withDefault(const Constant('draft'))();
  IntColumn get currencyId => integer().references(Currencies, #id)();

  /// Frozen at issue time; units per USD ×10⁴.
  IntColumn get rateE4 => integer().nullable()();
  IntColumn get subtotalMinor => integer().withDefault(const Constant(0))();
  IntColumn get discountMinor => integer().withDefault(const Constant(0))();
  IntColumn get totalMinor => integer().withDefault(const Constant(0))();
  IntColumn get totalBaseMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get issuedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}

class InvoiceItems extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get invoiceId => integer().references(Invoices, #id)();
  TextColumn get kind => textEnum<InvoiceItemKind>()();
  TextColumn get description => text()();
  IntColumn get productId => integer().nullable().references(Products, #id)();

  /// Qty ×100; default 1.00.
  IntColumn get qty => integer().withDefault(const Constant(100))();
  IntColumn get unitPriceMinor => integer()();
  IntColumn get lineTotalMinor => integer()();
  IntColumn get costBaseMinor => integer().withDefault(const Constant(0))();
}

class Payments extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get invoiceId => integer().references(Invoices, #id)();
  IntColumn get currencyId => integer().references(Currencies, #id)();
  IntColumn get amountMinor => integer()();
  IntColumn get rateE4 => integer()();

  /// Applied amount in the invoice's currency (minor units).
  IntColumn get appliedMinor => integer()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get method => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class ExpenseCategories extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
}

class Expenses extends Table with Timestamps, SoftDelete {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().nullable().references(ExpenseCategories, #id)();
  TextColumn get description => text()();
  IntColumn get amountMinor => integer()();
  IntColumn get currencyId => integer().references(Currencies, #id)();
  IntColumn get rateE4 => integer()();
  IntColumn get amountBaseMinor => integer()();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get notes => text().nullable()();
}
