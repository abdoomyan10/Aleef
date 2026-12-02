import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/visits/data/repositories/visits_repository_impl.dart';
import 'package:template/features/visits/domain/repositories/visits_repository.dart';
import 'package:template/features/visits/domain/usecases/save_visit_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SaveVisitUseCase useCase;

  setUp(() async {
    db = await openTestDatabase();
    useCase = SaveVisitUseCase(VisitsRepositoryImpl(db));
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int ownerId, int catPatientId, int horsePatientId})> seedPatients() async {
    final now = DateTime.now().toUtc();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final cat = await (db.select(db.species)..where((t) => t.nameAr.equals('قط'))).getSingle();
    final horse = await (db.select(db.species)..where((t) => t.nameAr.equals('حصان'))).getSingle();

    final catPatientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: cat.id,
            name: 'ميمي',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final horsePatientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: horse.id,
            name: 'صقر',
            usage: const Value(HorseUsage.sport),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return (ownerId: ownerId, catPatientId: catPatientId, horsePatientId: horsePatientId);
  }

  test('SaveVisit rejects field visit for non-equine', () async {
    final seeded = await seedPatients();
    final result = await useCase(
      SaveVisitParams(
        patientId: seeded.catPatientId,
        ownerId: seeded.ownerId,
        kind: VisitKind.field,
        visitedAt: DateTime.now().toUtc(),
        locationId: 1,
      ),
    );
    expect(result, isA<Err>());
    expect(result.failureOrNull?.code, 'field_visit_not_equine');
  });

  test('SaveVisit travel fee creates travel invoice item on draft invoice', () async {
    final seeded = await seedPatients();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final now = DateTime.now().toUtc();

    final result = await useCase(
      SaveVisitParams(
        patientId: seeded.horsePatientId,
        ownerId: seeded.ownerId,
        kind: VisitKind.field,
        visitedAt: now,
        travelFeeMinor: 2500,
        travelFeeCurrencyId: usd.id,
        weightGrams: 450000,
      ),
    );
    expect(result.isSuccess, isTrue);
    final visitId = result.valueOrNull!.visit.id;

    final invoice =
        await (db.select(db.invoices)..where(
              (t) =>
                  t.visitId.equals(visitId) &
                  t.status.equalsValue(InvoiceStatus.draft) &
                  t.deletedAt.isNull(),
            ))
            .getSingle();
    expect(invoice.currencyId, usd.id);
    expect(invoice.status, InvoiceStatus.draft);

    final travelItems =
        await (db.select(db.invoiceItems)..where(
              (t) =>
                  t.invoiceId.equals(invoice.id) &
                  t.kind.equalsValue(InvoiceItemKind.travel) &
                  t.deletedAt.isNull(),
            ))
            .get();
    expect(travelItems, hasLength(1));
    expect(travelItems.single.unitPriceMinor, 2500);
    expect(travelItems.single.lineTotalMinor, 2500);
    expect(invoice.totalMinor, 2500);

    final weights = await (db.select(
      db.patientWeights,
    )..where((t) => t.patientId.equals(seeded.horsePatientId))).get();
    expect(weights, hasLength(1));
    expect(weights.single.weightGrams, 450000);
  });
}
