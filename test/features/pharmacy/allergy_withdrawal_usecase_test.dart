import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import 'package:template/features/pharmacy/domain/repositories/pharmacy_repository.dart';
import 'package:template/features/pharmacy/domain/usecases/check_allergy_conflict_usecase.dart';
import 'package:template/features/pharmacy/domain/usecases/check_withdrawal_warning_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late CheckAllergyConflictUseCase allergy;
  late CheckWithdrawalWarningUseCase withdrawal;

  setUp(() async {
    db = await openTestDatabase();
    final repo = PharmacyRepositoryImpl(db);
    allergy = CheckAllergyConflictUseCase(repo);
    withdrawal = CheckWithdrawalWarningUseCase(repo);
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int sportHorseId, int leisureHorseId, int productId})> seed() async {
    final now = DateTime.now().toUtc();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final horse = await (db.select(db.species)..where((t) => t.nameAr.equals('حصان'))).getSingle();

    final sportHorseId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: horse.id,
            name: 'رياضي',
            usage: const Value(HorseUsage.sport),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final leisureHorseId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: horse.id,
            name: 'ترفيهي',
            usage: const Value(HorseUsage.leisure),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'بنسلين حقن',
            withdrawalPeriodDays: const Value(14),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    await db
        .into(db.patientAllergies)
        .insert(
          PatientAllergiesCompanion.insert(
            patientId: sportHorseId,
            allergen: 'بنسلين',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    return (sportHorseId: sportHorseId, leisureHorseId: leisureHorseId, productId: productId);
  }

  test(
    'CheckAllergyConflict matches allergen contained in product nameAr case-insensitively',
    () async {
      final seeded = await seed();
      final result = await allergy(
        CheckAllergyConflictParams(patientId: seeded.sportHorseId, productId: seeded.productId),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, hasLength(1));
      expect(result.valueOrNull!.single.allergy.allergen, 'بنسلين');
    },
  );

  test('CheckAllergyConflict returns empty when no match', () async {
    final seeded = await seed();
    final now = DateTime.now().toUtc();
    final otherId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'فيتامينات',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final result = await allergy(
      CheckAllergyConflictParams(patientId: seeded.sportHorseId, productId: otherId),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, isEmpty);
  });

  test('CheckWithdrawalWarning warns for sport horse with withdrawal period', () async {
    final seeded = await seed();
    final result = await withdrawal(
      CheckWithdrawalWarningParams(patientId: seeded.sportHorseId, productId: seeded.productId),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, isNotNull);
    expect(result.valueOrNull!.withdrawalPeriodDays, 14);
  });

  test('CheckWithdrawalWarning is null for leisure horse', () async {
    final seeded = await seed();
    final result = await withdrawal(
      CheckWithdrawalWarningParams(patientId: seeded.leisureHorseId, productId: seeded.productId),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, isNull);
  });
}
