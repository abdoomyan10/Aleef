import 'package:get_it/get_it.dart';

import '../../features/accounting/data/repositories/accounting_repository_impl.dart';
import '../../features/accounting/domain/repositories/accounting_repository.dart';
import '../../features/accounting/domain/usecases/issue_invoice_usecase.dart';
import '../../features/accounting/domain/usecases/record_payment_usecase.dart';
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
import '../../features/pharmacy/domain/usecases/dispense_product_usecase.dart';
import '../../features/vaccines/data/repositories/vaccines_repository_impl.dart';
import '../../features/vaccines/domain/repositories/vaccines_repository.dart';
import '../../features/vaccines/domain/usecases/give_vaccine_usecase.dart';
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
    ..registerLazySingleton<PharmacyRepository>(() => PharmacyRepositoryImpl(db))
    ..registerLazySingleton(() => DispenseProductUseCase(getIt()));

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
