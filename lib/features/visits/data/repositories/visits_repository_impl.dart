import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/money/money_math.dart';
import '../../domain/repositories/visits_repository.dart';
import '../../domain/visit_kind_policy.dart';

class VisitsRepositoryImpl implements VisitsRepository {
  VisitsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<VisitDetails>> saveVisit(SaveVisitParams params) async {
    try {
      final details = await _db.transaction(() async {
        final patient = await (_db.select(
          _db.patients,
        )..where((t) => t.id.equals(params.patientId) & t.deletedAt.isNull())).getSingleOrNull();
        if (patient == null) {
          throw NotFoundException('المريض غير موجود');
        }
        if (patient.ownerId != params.ownerId) {
          throw AppException('المالك لا يطابق المريض', code: 'validation');
        }

        final species = await (_db.select(
          _db.species,
        )..where((t) => t.id.equals(patient.speciesId))).getSingle();
        VisitKindPolicy.validate(kind: params.kind, isEquine: species.isEquine);

        final now = DateTime.now().toUtc();
        final visitedAt = params.visitedAt.toUtc();
        late final int visitId;

        if (params.id == null) {
          visitId = await _db
              .into(_db.visits)
              .insert(
                VisitsCompanion.insert(
                  patientId: params.patientId,
                  ownerId: params.ownerId,
                  appointmentId: Value(params.appointmentId),
                  kind: params.kind,
                  visitedAt: visitedAt,
                  chiefComplaint: Value(_trimOrNull(params.chiefComplaint)),
                  examination: Value(_trimOrNull(params.examination)),
                  diagnosis: Value(_trimOrNull(params.diagnosis)),
                  treatment: Value(_trimOrNull(params.treatment)),
                  notes: Value(_trimOrNull(params.notes)),
                  locationId: Value(params.locationId),
                  travelFeeMinor: Value(params.travelFeeMinor),
                  travelFeeCurrencyId: Value(params.travelFeeCurrencyId),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        } else {
          visitId = params.id!;
          final updated =
              await (_db.update(
                _db.visits,
              )..where((t) => t.id.equals(visitId) & t.deletedAt.isNull())).write(
                VisitsCompanion(
                  patientId: Value(params.patientId),
                  ownerId: Value(params.ownerId),
                  appointmentId: Value(params.appointmentId),
                  kind: Value(params.kind),
                  visitedAt: Value(visitedAt),
                  chiefComplaint: Value(_trimOrNull(params.chiefComplaint)),
                  examination: Value(_trimOrNull(params.examination)),
                  diagnosis: Value(_trimOrNull(params.diagnosis)),
                  treatment: Value(_trimOrNull(params.treatment)),
                  notes: Value(_trimOrNull(params.notes)),
                  locationId: Value(params.locationId),
                  travelFeeMinor: Value(params.travelFeeMinor),
                  travelFeeCurrencyId: Value(params.travelFeeCurrencyId),
                  updatedAt: Value(now),
                ),
              );
          if (updated == 0) {
            throw NotFoundException('الزيارة غير موجودة');
          }
        }

        if (params.weightGrams != null) {
          if (params.weightGrams! <= 0) {
            throw AppException('الوزن يجب أن يكون أكبر من صفر', code: 'validation');
          }
          await _db
              .into(_db.patientWeights)
              .insert(
                PatientWeightsCompanion.insert(
                  patientId: params.patientId,
                  weightGrams: params.weightGrams!,
                  measuredAt: visitedAt,
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        }

        await _replaceAttachments(visitId: visitId, paths: params.attachmentPaths, now: now);

        final invoice = await _ensureDraftInvoice(
          visitId: visitId,
          ownerId: params.ownerId,
          now: now,
        );
        await _syncTravelFeeItem(
          invoiceId: invoice.id,
          travelFeeMinor: params.travelFeeMinor,
          now: now,
        );

        return _loadVisitDetails(visitId);
      });
      return Success(details);
    } on StateError catch (e) {
      return Err(ValidationFailure(message: e.message, code: 'field_visit_not_equine'));
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<VisitDetails>> getVisit(int id) async {
    try {
      final details = await _loadVisitDetails(id);
      return Success(details);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<Visit>>> listPatientVisits(int patientId) async {
    try {
      final rows =
          await (_db.select(_db.visits)
                ..where((t) => t.patientId.equals(patientId) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.desc(t.visitedAt)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<PatientWeight>>> listPatientWeights(int patientId) async {
    try {
      final rows =
          await (_db.select(_db.patientWeights)
                ..where((t) => t.patientId.equals(patientId) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.measuredAt)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<VisitTextSuggestion>> suggestVisitText(int patientId) async {
    try {
      final visits =
          await (_db.select(_db.visits)
                ..where((t) => t.patientId.equals(patientId) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.desc(t.visitedAt)]))
              .get();

      String? pick(String? Function(Visit v) getter) {
        for (final v in visits) {
          final value = _trimOrNull(getter(v));
          if (value != null) return value;
        }
        return null;
      }

      return Success(
        VisitTextSuggestion(
          chiefComplaint: pick((v) => v.chiefComplaint),
          examination: pick((v) => v.examination),
          diagnosis: pick((v) => v.diagnosis),
          treatment: pick((v) => v.treatment),
        ),
      );
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Invoice>> ensureDraftInvoiceForVisit(
    EnsureDraftInvoiceForVisitParams params,
  ) async {
    try {
      final invoice = await _db.transaction(() async {
        return _ensureDraftInvoice(
          visitId: params.visitId,
          ownerId: params.ownerId,
          now: DateTime.now().toUtc(),
        );
      });
      return Success(invoice);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<VisitDetails> _loadVisitDetails(int id) async {
    final visit = await (_db.select(
      _db.visits,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (visit == null) {
      throw NotFoundException('الزيارة غير موجودة');
    }
    final attachments =
        await (_db.select(_db.visitAttachments)
              ..where((t) => t.visitId.equals(id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return VisitDetails(visit: visit, attachments: attachments);
  }

  Future<void> _replaceAttachments({
    required int visitId,
    required List<String> paths,
    required DateTime now,
  }) async {
    await (_db.update(_db.visitAttachments)
          ..where((t) => t.visitId.equals(visitId) & t.deletedAt.isNull()))
        .write(VisitAttachmentsCompanion(deletedAt: Value(now), updatedAt: Value(now)));

    for (final path in paths) {
      final trimmed = path.trim();
      if (trimmed.isEmpty) continue;
      await _db
          .into(_db.visitAttachments)
          .insert(
            VisitAttachmentsCompanion.insert(
              visitId: visitId,
              filePath: trimmed,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }
  }

  Future<Invoice> _ensureDraftInvoice({
    required int visitId,
    required int ownerId,
    required DateTime now,
  }) async {
    final existing =
        await (_db.select(_db.invoices)..where(
              (t) =>
                  t.visitId.equals(visitId) &
                  t.status.equalsValue(InvoiceStatus.draft) &
                  t.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (existing != null) {
      return existing;
    }

    final usd = await (_db.select(
      _db.currencies,
    )..where((t) => t.code.equals('USD'))).getSingleOrNull();
    if (usd == null) {
      throw AppException('عملة USD غير موجودة', code: 'missing_currency');
    }

    final id = await _db
        .into(_db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerId: ownerId,
            visitId: Value(visitId),
            status: const Value(InvoiceStatus.draft),
            currencyId: usd.id,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return (_db.select(_db.invoices)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> _syncTravelFeeItem({
    required int invoiceId,
    required int? travelFeeMinor,
    required DateTime now,
  }) async {
    final existingTravel =
        await (_db.select(_db.invoiceItems)..where(
              (t) =>
                  t.invoiceId.equals(invoiceId) &
                  t.kind.equalsValue(InvoiceItemKind.travel) &
                  t.deletedAt.isNull(),
            ))
            .get();

    for (final item in existingTravel) {
      await (_db.update(_db.invoiceItems)..where((t) => t.id.equals(item.id))).write(
        InvoiceItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    }

    final fee = travelFeeMinor;
    if (fee != null && fee > 0) {
      await _db
          .into(_db.invoiceItems)
          .insert(
            InvoiceItemsCompanion.insert(
              invoiceId: invoiceId,
              kind: InvoiceItemKind.travel,
              description: 'رسوم انتقال',
              qty: const Value(Quantity.scale),
              unitPriceMinor: fee,
              lineTotalMinor: fee,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    await _recalculateDraftTotals(invoiceId);
  }

  Future<void> _recalculateDraftTotals(int invoiceId) async {
    final items = await (_db.select(
      _db.invoiceItems,
    )..where((t) => t.invoiceId.equals(invoiceId) & t.deletedAt.isNull())).get();
    var subtotal = 0;
    for (final i in items) {
      subtotal += i.lineTotalMinor;
    }
    final invoice = await (_db.select(
      _db.invoices,
    )..where((t) => t.id.equals(invoiceId))).getSingle();
    final total = MoneyMath.applyDiscount(
      subtotalMinor: subtotal,
      discountMinor: invoice.discountMinor,
    );
    await (_db.update(_db.invoices)..where((t) => t.id.equals(invoiceId))).write(
      InvoicesCompanion(
        subtotalMinor: Value(subtotal),
        totalMinor: Value(total),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  static String? _trimOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
