import 'package:drift/drift.dart';

import 'database_opener.dart';
import 'seed/app_seed.dart';
import 'tables/accounting_tables.dart';
import 'tables/app_enums.dart';
import 'tables/clinic_tables.dart';
import 'tables/people_tables.dart';
import 'tables/pharmacy_tables.dart';
import 'tables/reference_tables.dart';
import 'tables/system_tables.dart';
import 'tables/vaccine_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Currencies,
    ExchangeRates,
    Species,
    Breeds,
    Settings,
    Owners,
    Locations,
    Patients,
    PatientAllergies,
    PatientWeights,
    Appointments,
    Visits,
    VisitAttachments,
    Vaccines,
    VaccineScheduleRules,
    VaccinationRecords,
    Dewormings,
    Suppliers,
    Products,
    StockBatches,
    StockMovements,
    Prescriptions,
    PrescriptionItems,
    Invoices,
    InvoiceItems,
    Payments,
    ExpenseCategories,
    Expenses,
    Reminders,
    BackupsLog,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  factory AppDatabase.open(ClinicDatabaseOpener opener) => AppDatabase(opener.open());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDatabase(this);
    },
    onUpgrade: stepByStep(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Step-by-step migrator ready for future schema bumps (empty at v1).
OnUpgrade stepByStep() {
  return (Migrator m, int from, int to) async {
    // Add `if (from < N)` blocks when bumping [AppDatabase.schemaVersion].
  };
}
