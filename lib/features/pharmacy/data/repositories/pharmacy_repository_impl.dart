import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/money/money_math.dart';
import '../../domain/repositories/pharmacy_repository.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  PharmacyRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<DispenseProductResult>> dispenseProduct(DispenseProductParams params) async {
    try {
      final result = await _db.transaction(() async {
        final invoice = await (_db.select(
          _db.invoices,
        )..where((t) => t.id.equals(params.invoiceId) & t.deletedAt.isNull())).getSingleOrNull();
        if (invoice == null) {
          throw NotFoundException('الفاتورة غير موجودة');
        }
        if (invoice.status != InvoiceStatus.draft) {
          throw InvoiceNotEditableException(params.invoiceId);
        }

        final product = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(params.productId) & t.deletedAt.isNull())).getSingleOrNull();
        if (product == null) {
          throw NotFoundException('المنتج غير موجود');
        }

        final requested = params.qty.scaled;
        final batches =
            await (_db.select(_db.stockBatches)
                  ..where((t) => t.productId.equals(params.productId) & t.deletedAt.isNull())
                  ..orderBy([
                    (t) => OrderingTerm(expression: t.expiryDate, mode: OrderingMode.asc),
                    (t) => OrderingTerm(expression: t.id, mode: OrderingMode.asc),
                  ]))
                .get();

        final positiveBatches = [
          for (final b in batches)
            if (b.qtyRemaining > 0) b,
        ];

        var remaining = requested;
        var available = 0;
        for (final b in positiveBatches) {
          available += b.qtyRemaining;
        }
        if (available < remaining) {
          throw InsufficientStockException(
            productId: params.productId,
            requestedScaled: requested,
            availableScaled: available,
          );
        }

        final movementIds = <int>[];
        var totalCostBase = 0;
        final now = DateTime.now().toUtc();

        for (final batch in positiveBatches) {
          if (remaining <= 0) break;
          final batchQty = batch.qtyRemaining;
          final take = remaining < batchQty ? remaining : batchQty;

          await (_db.update(_db.stockBatches)..where((t) => t.id.equals(batch.id))).write(
            StockBatchesCompanion(qtyRemaining: Value(batchQty - take), updatedAt: Value(now)),
          );

          final lineCostMinor = (batch.costMinor * take) ~/ Quantity.scale;
          totalCostBase += MoneyMath.toBase(
            amountMinor: lineCostMinor,
            unitsPerUsdE4: batch.costRateE4,
            fromDecimalPlaces: 2,
          );

          final movId = await _db
              .into(_db.stockMovements)
              .insert(
                StockMovementsCompanion.insert(
                  batchId: batch.id,
                  productId: params.productId,
                  type: StockMovementType.dispense,
                  qtyDelta: -take,
                  refType: const Value('invoice'),
                  refId: Value(params.invoiceId),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
          movementIds.add(movId);
          remaining -= take;
        }

        final lineTotal = (params.unitPriceMinor * requested) ~/ Quantity.scale;
        final itemId = await _db
            .into(_db.invoiceItems)
            .insert(
              InvoiceItemsCompanion.insert(
                invoiceId: params.invoiceId,
                kind: InvoiceItemKind.product,
                description: params.description ?? product.nameAr,
                productId: Value(params.productId),
                qty: Value(requested),
                unitPriceMinor: params.unitPriceMinor,
                lineTotalMinor: lineTotal,
                costBaseMinor: Value(totalCostBase),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        await _recalculateDraftTotals(params.invoiceId);
        return DispenseProductResult(invoiceItemId: itemId, movementIds: movementIds);
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<PrescriptionDetails>> savePrescription(SavePrescriptionParams params) async {
    try {
      final details = await _db.transaction(() async {
        final patient = await (_db.select(
          _db.patients,
        )..where((t) => t.id.equals(params.patientId) & t.deletedAt.isNull())).getSingleOrNull();
        if (patient == null) throw NotFoundException('المريض غير موجود');

        final now = DateTime.now().toUtc();
        late final int prescriptionId;

        if (params.id == null) {
          prescriptionId = await _db
              .into(_db.prescriptions)
              .insert(
                PrescriptionsCompanion.insert(
                  visitId: Value(params.visitId),
                  patientId: params.patientId,
                  prescribedAt: params.prescribedAt.toUtc(),
                  notes: Value(_trimOrNull(params.notes)),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        } else {
          prescriptionId = params.id!;
          final n =
              await (_db.update(
                _db.prescriptions,
              )..where((t) => t.id.equals(prescriptionId) & t.deletedAt.isNull())).write(
                PrescriptionsCompanion(
                  visitId: Value(params.visitId),
                  patientId: Value(params.patientId),
                  prescribedAt: Value(params.prescribedAt.toUtc()),
                  notes: Value(_trimOrNull(params.notes)),
                  updatedAt: Value(now),
                ),
              );
          if (n == 0) throw NotFoundException('الوصفة غير موجودة');

          await (_db.update(_db.prescriptionItems)
                ..where((t) => t.prescriptionId.equals(prescriptionId) & t.deletedAt.isNull()))
              .write(PrescriptionItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
        }

        for (final item in params.items) {
          if (item.qty.scaled <= 0) {
            throw AppException('كمية بند الوصفة يجب أن تكون أكبر من صفر', code: 'validation');
          }
          final product = await (_db.select(
            _db.products,
          )..where((t) => t.id.equals(item.productId) & t.deletedAt.isNull())).getSingleOrNull();
          if (product == null) throw NotFoundException('المنتج غير موجود');

          await _db
              .into(_db.prescriptionItems)
              .insert(
                PrescriptionItemsCompanion.insert(
                  prescriptionId: prescriptionId,
                  productId: item.productId,
                  qty: item.qty.scaled,
                  dosage: Value(_trimOrNull(item.dosage)),
                  durationText: Value(_trimOrNull(item.durationText)),
                  instructions: Value(_trimOrNull(item.instructions)),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        }

        return _loadPrescription(prescriptionId);
      });
      return Success(details);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<PrescriptionDetails>> getPrescription(int id) async {
    try {
      return Success(await _loadPrescription(id));
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<Prescription>>> listPrescriptionsByPatient(int patientId) async {
    try {
      final rows =
          await (_db.select(_db.prescriptions)
                ..where((t) => t.patientId.equals(patientId) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.desc(t.prescribedAt)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> softDeletePrescription(int id) async {
    try {
      final now = DateTime.now().toUtc();
      final n = await (_db.update(_db.prescriptions)..where((t) => t.id.equals(id))).write(
        PrescriptionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      if (n == 0) {
        return const Err(NotFoundFailure(message: 'الوصفة غير موجودة'));
      }
      await (_db.update(_db.prescriptionItems)
            ..where((t) => t.prescriptionId.equals(id) & t.deletedAt.isNull()))
          .write(PrescriptionItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
      return const Success(true);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<PrescriptionTemplateDetails>>> listPrescriptionTemplates() async {
    try {
      final templates =
          await (_db.select(_db.prescriptionTemplates)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.nameAr)]))
              .get();
      final out = <PrescriptionTemplateDetails>[];
      for (final t in templates) {
        final items =
            await (_db.select(_db.prescriptionTemplateItems)
                  ..where((i) => i.templateId.equals(t.id) & i.deletedAt.isNull())
                  ..orderBy([(i) => OrderingTerm.asc(i.id)]))
                .get();
        out.add(PrescriptionTemplateDetails(template: t, items: items));
      }
      return Success(out);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<PrescriptionTemplateDetails>> savePrescriptionTemplate(
    SavePrescriptionTemplateParams params,
  ) async {
    try {
      final details = await _db.transaction(() async {
        if (params.nameAr.trim().isEmpty) {
          throw AppException('اسم القالب مطلوب', code: 'validation');
        }
        final now = DateTime.now().toUtc();
        late final int templateId;

        if (params.id == null) {
          templateId = await _db
              .into(_db.prescriptionTemplates)
              .insert(
                PrescriptionTemplatesCompanion.insert(
                  nameAr: params.nameAr.trim(),
                  notes: Value(_trimOrNull(params.notes)),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        } else {
          templateId = params.id!;
          final n =
              await (_db.update(
                _db.prescriptionTemplates,
              )..where((t) => t.id.equals(templateId) & t.deletedAt.isNull())).write(
                PrescriptionTemplatesCompanion(
                  nameAr: Value(params.nameAr.trim()),
                  notes: Value(_trimOrNull(params.notes)),
                  updatedAt: Value(now),
                ),
              );
          if (n == 0) throw NotFoundException('قالب الوصفة غير موجود');

          await (_db.update(
            _db.prescriptionTemplateItems,
          )..where((t) => t.templateId.equals(templateId) & t.deletedAt.isNull())).write(
            PrescriptionTemplateItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
        }

        for (final item in params.items) {
          await _db
              .into(_db.prescriptionTemplateItems)
              .insert(
                PrescriptionTemplateItemsCompanion.insert(
                  templateId: templateId,
                  productId: Value(item.productId),
                  productNameHint: Value(_trimOrNull(item.productNameHint)),
                  dosage: Value(_trimOrNull(item.dosage)),
                  durationText: Value(_trimOrNull(item.durationText)),
                  instructions: Value(_trimOrNull(item.instructions)),
                  qty: Value(item.qty.scaled),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        }

        final template = await (_db.select(
          _db.prescriptionTemplates,
        )..where((t) => t.id.equals(templateId))).getSingle();
        final items =
            await (_db.select(_db.prescriptionTemplateItems)
                  ..where((t) => t.templateId.equals(templateId) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.asc(t.id)]))
                .get();
        return PrescriptionTemplateDetails(template: template, items: items);
      });
      return Success(details);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<AllergyConflict>>> checkAllergyConflict(
    CheckAllergyConflictParams params,
  ) async {
    try {
      final product = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(params.productId) & t.deletedAt.isNull())).getSingleOrNull();
      if (product == null) {
        return const Err(NotFoundFailure(message: 'المنتج غير موجود'));
      }

      final allergies = await (_db.select(
        _db.patientAllergies,
      )..where((t) => t.patientId.equals(params.patientId) & t.deletedAt.isNull())).get();

      final name = product.nameAr.toLowerCase();
      final conflicts = <AllergyConflict>[];
      for (final allergy in allergies) {
        final allergen = allergy.allergen.trim().toLowerCase();
        if (allergen.isEmpty) continue;
        if (name.contains(allergen) || allergen.contains(name)) {
          conflicts.add(AllergyConflict(allergy: allergy, product: product));
        }
      }
      return Success(conflicts);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<WithdrawalWarning?>> checkWithdrawalWarning(
    CheckWithdrawalWarningParams params,
  ) async {
    try {
      final patient = await (_db.select(
        _db.patients,
      )..where((t) => t.id.equals(params.patientId) & t.deletedAt.isNull())).getSingleOrNull();
      if (patient == null) {
        return const Err(NotFoundFailure(message: 'المريض غير موجود'));
      }

      final product = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(params.productId) & t.deletedAt.isNull())).getSingleOrNull();
      if (product == null) {
        return const Err(NotFoundFailure(message: 'المنتج غير موجود'));
      }

      if (patient.usage == HorseUsage.sport && product.withdrawalPeriodDays != null) {
        return Success(
          WithdrawalWarning(
            patientId: params.patientId,
            productId: params.productId,
            withdrawalPeriodDays: product.withdrawalPeriodDays!,
          ),
        );
      }
      return const Success(null);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<PrescriptionDetails> _loadPrescription(int id) async {
    final prescription = await (_db.select(
      _db.prescriptions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (prescription == null) throw NotFoundException('الوصفة غير موجودة');
    final items =
        await (_db.select(_db.prescriptionItems)
              ..where((t) => t.prescriptionId.equals(id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return PrescriptionDetails(prescription: prescription, items: items);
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
