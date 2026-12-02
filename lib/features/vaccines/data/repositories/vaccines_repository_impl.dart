import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/vaccines_repository.dart';

class VaccinesRepositoryImpl implements VaccinesRepository {
  VaccinesRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<GiveVaccineResult>> giveVaccine(GiveVaccineParams params) async {
    try {
      final result = await _db.transaction(() async {
        final patient = await (_db.select(
          _db.patients,
        )..where((t) => t.id.equals(params.patientId) & t.deletedAt.isNull())).getSingleOrNull();
        if (patient == null) {
          throw NotFoundException('المريض غير موجود');
        }

        final vaccine = await (_db.select(
          _db.vaccines,
        )..where((t) => t.id.equals(params.vaccineId))).getSingleOrNull();
        if (vaccine == null) {
          throw NotFoundException('اللقاح غير موجود');
        }

        if (params.productId != null) {
          await _dispenseVaccineStock(
            productId: params.productId!,
            qtyScaled: params.qty.scaled,
            refId: params.patientId,
          );
        }

        final nextDue = await _computeNextDue(
          vaccineId: params.vaccineId,
          speciesId: patient.speciesId,
          doseNumber: params.doseNumber,
          givenAt: params.givenAt,
        );

        final now = DateTime.now().toUtc();
        final recordId = await _db
            .into(_db.vaccinationRecords)
            .insert(
              VaccinationRecordsCompanion.insert(
                patientId: params.patientId,
                vaccineId: params.vaccineId,
                productId: Value(params.productId),
                visitId: Value(params.visitId),
                givenAt: params.givenAt.toUtc(),
                nextDueDate: Value(nextDue),
                doseNumber: Value(params.doseNumber),
                lotNumber: Value(params.lotNumber),
                notes: Value(params.notes),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        int? reminderId;
        if (nextDue != null) {
          reminderId = await _upsertReminder(
            sourceId: recordId,
            fireAt: nextDue,
            title: 'تذكير لقاح: ${vaccine.nameAr}',
            body: 'موعد اللقاح التالي لـ ${patient.name}',
          );
        }

        return GiveVaccineResult(recordId: recordId, nextDueDate: nextDue, reminderId: reminderId);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<void> _dispenseVaccineStock({
    required int productId,
    required int qtyScaled,
    required int refId,
  }) async {
    final batches =
        await (_db.select(_db.stockBatches)
              ..where((t) => t.productId.equals(productId) & t.deletedAt.isNull())
              ..orderBy([
                (t) => OrderingTerm(expression: t.expiryDate, mode: OrderingMode.asc),
                (t) => OrderingTerm(expression: t.id),
              ]))
            .get();
    final positive = [
      for (final b in batches)
        if (b.qtyRemaining > 0) b,
    ];
    var remaining = qtyScaled;
    var available = 0;
    for (final b in positive) {
      available += b.qtyRemaining;
    }
    if (available < remaining) {
      throw InsufficientStockException(
        productId: productId,
        requestedScaled: qtyScaled,
        availableScaled: available,
      );
    }

    final now = DateTime.now().toUtc();
    for (final batch in positive) {
      if (remaining <= 0) break;
      final batchQty = batch.qtyRemaining;
      final take = remaining < batchQty ? remaining : batchQty;
      await (_db.update(_db.stockBatches)..where((t) => t.id.equals(batch.id))).write(
        StockBatchesCompanion(qtyRemaining: Value(batchQty - take), updatedAt: Value(now)),
      );
      await _db
          .into(_db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              batchId: batch.id,
              productId: productId,
              type: StockMovementType.dispense,
              qtyDelta: -take,
              refType: const Value('vaccination'),
              refId: Value(refId),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      remaining -= take;
    }
  }

  Future<DateTime?> _computeNextDue({
    required int vaccineId,
    required int speciesId,
    required int doseNumber,
    required DateTime givenAt,
  }) async {
    final rule =
        await (_db.select(_db.vaccineScheduleRules)..where(
              (t) =>
                  t.vaccineId.equals(vaccineId) &
                  t.speciesId.equals(speciesId) &
                  t.doseNumber.equals(doseNumber),
            ))
            .getSingleOrNull() ??
        await (_db.select(_db.vaccineScheduleRules)
              ..where((t) => t.vaccineId.equals(vaccineId) & t.speciesId.equals(speciesId))
              ..orderBy([(t) => OrderingTerm.asc(t.doseNumber)])
              ..limit(1))
            .getSingleOrNull();

    if (rule == null) return null;
    return givenAt.toUtc().add(Duration(days: rule.intervalDays));
  }

  Future<int> _upsertReminder({
    required int sourceId,
    required DateTime fireAt,
    required String title,
    required String body,
  }) async {
    final existing =
        await (_db.select(
              _db.reminders,
            )..where((t) => t.kind.equalsValue(ReminderKind.vaccine) & t.sourceId.equals(sourceId)))
            .get()
            .then(
              (rows) => rows
                  .where((r) => r.sourceType == ReminderSourceType.vaccinationRecord)
                  .firstOrNull,
            );

    final now = DateTime.now().toUtc();
    if (existing != null) {
      await (_db.update(_db.reminders)..where((t) => t.id.equals(existing.id))).write(
        RemindersCompanion(
          fireAt: Value(fireAt),
          title: Value(title),
          body: Value(body),
          status: const Value(ReminderStatus.pending),
          updatedAt: Value(now),
        ),
      );
      return existing.id;
    }

    return _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            kind: ReminderKind.vaccine,
            sourceType: ReminderSourceType.vaccinationRecord,
            sourceId: sourceId,
            fireAt: fireAt,
            title: title,
            body: Value(body),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }
}
