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
    PrescriptionTemplates,
    PrescriptionTemplateItems,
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDatabase(this);
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(appointments, appointments.type);
        await m.addColumn(appointments, appointments.status);
        await m.addColumn(appointments, appointments.recurrenceRule);
        await m.addColumn(appointments, appointments.locationId);

        await m.addColumn(visits, visits.examination);
        await m.addColumn(visits, visits.treatment);

        await m.addColumn(products, products.category);
        await m.addColumn(products, products.sellPriceMinor);
        await m.addColumn(products, products.sellCurrencyId);
        await m.addColumn(products, products.requiresPrescription);
        await m.addColumn(products, products.doseMgPerKg);
        await m.addColumn(products, products.concentrationMgPerMl);

        await m.addColumn(prescriptionItems, prescriptionItems.durationText);

        await m.createTable(prescriptionTemplates);
        await m.createTable(prescriptionTemplateItems);

        await customStatement(
          "UPDATE appointments SET status = 'completed' WHERE is_completed = 1",
        );

        final now = DateTime.now().toUtc();
        const defaults = {
          'appointment_duration_checkup_min': '30',
          'appointment_duration_vaccine_min': '20',
          'appointment_duration_surgery_min': '90',
          'appointment_duration_follow_up_min': '20',
          'appointment_duration_emergency_min': '45',
          'morning_digest_hour': '7',
        };
        for (final e in defaults.entries) {
          final existing = await (select(
            settings,
          )..where((t) => t.key.equals(e.key))).getSingleOrNull();
          if (existing == null) {
            await into(settings).insert(
              SettingsCompanion.insert(
                key: e.key,
                value: e.value,
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
          }
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
