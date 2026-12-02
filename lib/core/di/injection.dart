import 'package:get_it/get_it.dart';

import '../../features/accounting/data/repositories/accounting_repository_impl.dart';
import '../../features/accounting/domain/repositories/accounting_repository.dart';
import '../../features/accounting/domain/usecases/issue_invoice_usecase.dart';
import '../../features/accounting/domain/usecases/record_payment_usecase.dart';
import '../../features/appointments/data/repositories/appointments_repository_impl.dart';
import '../../features/appointments/domain/repositories/appointments_repository.dart';
import '../../features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import '../../features/appointments/domain/usecases/check_appointment_conflict_usecase.dart';
import '../../features/appointments/domain/usecases/get_appointment_usecase.dart';
import '../../features/appointments/domain/usecases/list_appointments_usecase.dart';
import '../../features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import '../../features/appointments/domain/usecases/save_appointment_usecase.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/domain/usecases/adjust_stock_usecase.dart';
import '../../features/inventory/domain/usecases/build_shortage_share_text_usecase.dart';
import '../../features/inventory/domain/usecases/get_product_usecase.dart';
import '../../features/inventory/domain/usecases/list_product_movements_usecase.dart';
import '../../features/inventory/domain/usecases/list_products_usecase.dart';
import '../../features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import '../../features/inventory/domain/usecases/list_suppliers_usecase.dart';
import '../../features/inventory/domain/usecases/receive_stock_usecase.dart';
import '../../features/inventory/domain/usecases/rebuild_stock_reminders_usecase.dart';
import '../../features/inventory/domain/usecases/save_product_usecase.dart';
import '../../features/inventory/domain/usecases/save_supplier_usecase.dart';
import '../../features/owners/data/repositories/owners_repository_impl.dart';
import '../../features/owners/domain/repositories/owners_repository.dart';
import '../../features/owners/domain/usecases/get_owner_usecase.dart';
import '../../features/owners/domain/usecases/list_owners_usecase.dart';
import '../../features/owners/domain/usecases/save_owner_usecase.dart';
import '../../features/patients/data/repositories/patients_repository_impl.dart';
import '../../features/patients/domain/repositories/patients_repository.dart';
import '../../features/patients/domain/usecases/get_patient_usecase.dart';
import '../../features/patients/domain/usecases/list_breeds_usecase.dart';
import '../../features/patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../features/patients/domain/usecases/list_species_usecase.dart';
import '../../features/patients/domain/usecases/save_patient_usecase.dart';
import '../../features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import '../../features/pharmacy/domain/repositories/pharmacy_repository.dart';
import '../../features/pharmacy/domain/usecases/check_allergy_conflict_usecase.dart';
import '../../features/pharmacy/domain/usecases/check_withdrawal_warning_usecase.dart';
import '../../features/pharmacy/domain/usecases/dispense_product_usecase.dart';
import '../../features/pharmacy/domain/usecases/list_prescription_templates_usecase.dart';
import '../../features/pharmacy/domain/usecases/save_prescription_template_usecase.dart';
import '../../features/pharmacy/domain/usecases/save_prescription_usecase.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_appointment_durations_usecase.dart';
import '../../features/settings/domain/usecases/get_setting_usecase.dart';
import '../../features/settings/domain/usecases/save_setting_usecase.dart';
import '../../features/vaccines/data/repositories/vaccines_repository_impl.dart';
import '../../features/vaccines/domain/repositories/vaccines_repository.dart';
import '../../features/vaccines/domain/usecases/give_vaccine_usecase.dart';
import '../../features/visits/data/repositories/visits_repository_impl.dart';
import '../../features/visits/domain/repositories/visits_repository.dart';
import '../../features/visits/domain/usecases/ensure_draft_invoice_for_visit_usecase.dart';
import '../../features/visits/domain/usecases/get_visit_usecase.dart';
import '../../features/visits/domain/usecases/list_patient_visits_usecase.dart';
import '../../features/visits/domain/usecases/list_patient_weights_usecase.dart';
import '../../features/visits/domain/usecases/save_visit_usecase.dart';
import '../../features/visits/domain/usecases/suggest_visit_text_usecase.dart';
import '../database/app_database.dart';
import '../database/database_opener.dart';
import '../notifications/reminder_scheduler.dart';
import 'database_module.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies({ClinicDatabaseOpener? opener}) async {
  if (getIt.isRegistered<AppDatabase>()) {
    return;
  }

  await DatabaseModule.register(getIt, opener: opener);

  getIt.registerLazySingleton<ReminderScheduler>(
    () => ReminderSchedulerImpl(db: getIt<AppDatabase>()),
  );

  registerFeatureDependencies();
}

void registerFeatureDependencies() {
  final db = getIt<AppDatabase>();

  getIt
    ..registerLazySingleton<OwnersRepository>(() => OwnersRepositoryImpl(db))
    ..registerLazySingleton(() => ListOwnersUseCase(getIt()))
    ..registerLazySingleton(() => GetOwnerUseCase(getIt()))
    ..registerLazySingleton(() => SaveOwnerUseCase(getIt()));

  getIt
    ..registerLazySingleton<PatientsRepository>(() => PatientsRepositoryImpl(db))
    ..registerLazySingleton(() => ListPatientsByOwnerUseCase(getIt()))
    ..registerLazySingleton(() => GetPatientUseCase(getIt()))
    ..registerLazySingleton(() => SavePatientUseCase(getIt()))
    ..registerLazySingleton(() => ListSpeciesUseCase(getIt()))
    ..registerLazySingleton(() => ListBreedsUseCase(getIt()));

  getIt
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(db))
    ..registerLazySingleton(() => GetSettingUseCase(getIt()))
    ..registerLazySingleton(() => SaveSettingUseCase(getIt()))
    ..registerLazySingleton(() => GetAppointmentDurationsUseCase(getIt()));

  getIt
    ..registerLazySingleton<AppointmentsRepository>(() => AppointmentsRepositoryImpl(db))
    ..registerLazySingleton(() => ListAppointmentsUseCase(getIt()))
    ..registerLazySingleton(() => GetAppointmentUseCase(getIt()))
    ..registerLazySingleton(() => SaveAppointmentUseCase(getIt(), getIt()))
    ..registerLazySingleton(() => CheckAppointmentConflictUseCase(getIt()))
    ..registerLazySingleton(() => CancelAppointmentUseCase(getIt(), getIt()))
    ..registerLazySingleton(() => MarkAppointmentAttendedUseCase(getIt(), getIt()));

  getIt
    ..registerLazySingleton<InventoryRepository>(() => InventoryRepositoryImpl(db))
    ..registerLazySingleton(() => ListProductsUseCase(getIt()))
    ..registerLazySingleton(() => GetProductUseCase(getIt()))
    ..registerLazySingleton(() => SaveProductUseCase(getIt()))
    ..registerLazySingleton(() => ListSuppliersUseCase(getIt()))
    ..registerLazySingleton(() => SaveSupplierUseCase(getIt()))
    ..registerLazySingleton(() => ReceiveStockUseCase(getIt(), getIt()))
    ..registerLazySingleton(() => AdjustStockUseCase(getIt(), getIt()))
    ..registerLazySingleton(() => ListStockOverviewUseCase(getIt()))
    ..registerLazySingleton(() => ListProductMovementsUseCase(getIt()))
    ..registerLazySingleton(() => BuildShortageShareTextUseCase(getIt()))
    ..registerLazySingleton(() => RebuildStockRemindersUseCase(getIt(), getIt()));

  getIt
    ..registerLazySingleton<VisitsRepository>(() => VisitsRepositoryImpl(db))
    ..registerLazySingleton(() => SaveVisitUseCase(getIt()))
    ..registerLazySingleton(() => GetVisitUseCase(getIt()))
    ..registerLazySingleton(() => ListPatientVisitsUseCase(getIt()))
    ..registerLazySingleton(() => ListPatientWeightsUseCase(getIt()))
    ..registerLazySingleton(() => SuggestVisitTextUseCase(getIt()))
    ..registerLazySingleton(() => EnsureDraftInvoiceForVisitUseCase(getIt()));

  getIt
    ..registerLazySingleton<PharmacyRepository>(() => PharmacyRepositoryImpl(db))
    ..registerLazySingleton(() => DispenseProductUseCase(getIt()))
    ..registerLazySingleton(() => SavePrescriptionUseCase(getIt()))
    ..registerLazySingleton(() => ListPrescriptionTemplatesUseCase(getIt()))
    ..registerLazySingleton(() => SavePrescriptionTemplateUseCase(getIt()))
    ..registerLazySingleton(() => CheckAllergyConflictUseCase(getIt()))
    ..registerLazySingleton(() => CheckWithdrawalWarningUseCase(getIt()));

  getIt
    ..registerLazySingleton<AccountingRepository>(() => AccountingRepositoryImpl(db))
    ..registerLazySingleton(() => IssueInvoiceUseCase(getIt()))
    ..registerLazySingleton(() => RecordPaymentUseCase(getIt()));

  getIt
    ..registerLazySingleton<VaccinesRepository>(() => VaccinesRepositoryImpl(db))
    ..registerLazySingleton(() => GiveVaccineUseCase(getIt()));
}

/// Resets GetIt — for tests only.
Future<void> resetDependencies() async {
  await getIt.reset();
}
