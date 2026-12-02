import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/features/visits/data/repositories/visits_repository_impl.dart';
import 'package:template/features/visits/domain/repositories/visits_repository.dart';
import 'package:template/features/visits/domain/usecases/save_visit_usecase.dart';

import 'helpers/integration_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SaveVisitUseCase saveVisit;

  setUp(() async {
    db = await openMemoryDb();
    saveVisit = SaveVisitUseCase(VisitsRepositoryImpl(db));
  });

  tearDown(() => db.close());

  test('field visit for horse creates travel invoice item', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final horse = await (db.select(db.species)..where((t) => t.nameAr.equals('حصان'))).getSingle();
    final locationId = await db
        .into(db.locations)
        .insert(
          LocationsCompanion.insert(name: 'إسطبل', createdAt: Value(now), updatedAt: Value(now)),
        );
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مربي', createdAt: Value(now), updatedAt: Value(now)));
    final patientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: horse.id,
            name: 'صقر',
            locationId: Value(locationId),
            usage: const Value(HorseUsage.sport),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final result = await saveVisit(
      SaveVisitParams(
        patientId: patientId,
        ownerId: ownerId,
        kind: VisitKind.field,
        visitedAt: now,
        locationId: locationId,
        travelFeeMinor: 4000,
        travelFeeCurrencyId: usd.id,
      ),
    );
    expect(result.isSuccess, isTrue);
    final visit = result.valueOrNull!.visit;
    expect(visit.kind, VisitKind.field);

    final invoice =
        await (db.select(db.invoices)..where(
              (t) =>
                  t.visitId.equals(visit.id) &
                  t.status.equalsValue(InvoiceStatus.draft) &
                  t.deletedAt.isNull(),
            ))
            .getSingle();
    final travel =
        await (db.select(db.invoiceItems)..where(
              (t) =>
                  t.invoiceId.equals(invoice.id) &
                  t.kind.equalsValue(InvoiceItemKind.travel) &
                  t.deletedAt.isNull(),
            ))
            .get();
    expect(travel, hasLength(1));
    expect(travel.single.lineTotalMinor, 4000);
  });
}
