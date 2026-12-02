import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/money/money_math.dart';
import '../../domain/repositories/accounting_repository.dart';

class AccountingRepositoryImpl implements AccountingRepository {
  AccountingRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<IssueInvoiceResult>> issueInvoice(IssueInvoiceParams params) async {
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

        final currency = await (_db.select(
          _db.currencies,
        )..where((t) => t.id.equals(invoice.currencyId))).getSingle();

        final rate = await _latestRate(invoice.currencyId);
        final items = await (_db.select(
          _db.invoiceItems,
        )..where((t) => t.invoiceId.equals(params.invoiceId) & t.deletedAt.isNull())).get();
        final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotalMinor);
        final total = MoneyMath.applyDiscount(
          subtotalMinor: subtotal,
          discountMinor: invoice.discountMinor,
        );
        final totalBase = MoneyMath.toBase(
          amountMinor: total,
          unitsPerUsdE4: rate,
          fromDecimalPlaces: currency.decimalPlaces,
        );
        final now = DateTime.now().toUtc();

        await (_db.update(_db.invoices)..where((t) => t.id.equals(params.invoiceId))).write(
          InvoicesCompanion(
            status: const Value(InvoiceStatus.issued),
            rateE4: Value(rate),
            subtotalMinor: Value(subtotal),
            totalMinor: Value(total),
            totalBaseMinor: Value(totalBase),
            issuedAt: Value(now),
            updatedAt: Value(now),
          ),
        );

        return IssueInvoiceResult(
          invoiceId: params.invoiceId,
          rateE4: rate,
          totalMinor: total,
          totalBaseMinor: totalBase,
        );
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<RecordPaymentResult>> recordPayment(RecordPaymentParams params) async {
    try {
      final result = await _db.transaction(() async {
        final invoice = await (_db.select(
          _db.invoices,
        )..where((t) => t.id.equals(params.invoiceId) & t.deletedAt.isNull())).getSingleOrNull();
        if (invoice == null) {
          throw NotFoundException('الفاتورة غير موجودة');
        }
        if (invoice.status != InvoiceStatus.issued) {
          throw AppException('لا يمكن تسجيل دفعة إلا لفاتورة صادرة', code: 'invoice_not_issued');
        }
        if (invoice.rateE4 == null) {
          throw AppException('سعر الصرف غير مجمّد على الفاتورة', code: 'missing_rate');
        }

        final invoiceCurrency = await (_db.select(
          _db.currencies,
        )..where((t) => t.id.equals(invoice.currencyId))).getSingle();
        final payCurrency = await (_db.select(
          _db.currencies,
        )..where((t) => t.id.equals(params.currencyId))).getSingle();

        final suggested = MoneyMath.convert(
          amountMinor: params.amountMinor,
          fromRateE4: params.rateE4,
          toRateE4: invoice.rateE4!,
          fromDecimalPlaces: payCurrency.decimalPlaces,
          toDecimalPlaces: invoiceCurrency.decimalPlaces,
        );
        final applied = params.appliedMinor ?? suggested;

        final existing = await (_db.select(
          _db.payments,
        )..where((t) => t.invoiceId.equals(params.invoiceId) & t.deletedAt.isNull())).get();
        final paidSoFar = existing.fold<int>(0, (s, p) => s + p.appliedMinor);
        if (paidSoFar + applied > invoice.totalMinor) {
          throw PaymentOverflowException();
        }

        final now = params.paidAt?.toUtc() ?? DateTime.now().toUtc();
        final paymentId = await _db
            .into(_db.payments)
            .insert(
              PaymentsCompanion.insert(
                invoiceId: params.invoiceId,
                currencyId: params.currencyId,
                amountMinor: params.amountMinor,
                rateE4: params.rateE4,
                appliedMinor: applied,
                paidAt: now,
                method: Value(params.method),
                notes: Value(params.notes),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );

        return RecordPaymentResult(
          paymentId: paymentId,
          appliedMinor: applied,
          remainingMinor: invoice.totalMinor - paidSoFar - applied,
        );
      });
      return Success(result);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  Future<int> _latestRate(int currencyId) async {
    final row =
        await (_db.select(_db.exchangeRates)
              ..where((t) => t.currencyId.equals(currencyId))
              ..orderBy([(t) => OrderingTerm.desc(t.effectiveAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw AppException('لا يوجد سعر صرف للعملة', code: 'missing_exchange_rate');
    }
    return row.unitsPerUsdE4;
  }
}
