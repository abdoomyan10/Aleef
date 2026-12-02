import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/features/accounting/data/repositories/accounting_repository_impl.dart';
import 'package:template/features/accounting/domain/repositories/accounting_repository.dart';
import 'package:template/features/accounting/domain/usecases/issue_invoice_usecase.dart';
import 'package:template/features/accounting/domain/usecases/record_payment_usecase.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late IssueInvoiceUseCase issue;
  late RecordPaymentUseCase pay;

  setUp(() async {
    db = await openTestDatabase();
    final repo = AccountingRepositoryImpl(db);
    issue = IssueInvoiceUseCase(repo);
    pay = RecordPaymentUseCase(repo);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> seedDraftInvoice() async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final invoiceId = await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerId: ownerId,
            currencyId: usd.id,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.invoiceItems)
        .insert(
          InvoiceItemsCompanion.insert(
            invoiceId: invoiceId,
            kind: InvoiceItemKind.service,
            description: 'كشف',
            unitPriceMinor: 1000,
            lineTotalMinor: 1000,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return invoiceId;
  }

  test('IssueInvoice freezes rate and total_base', () async {
    final id = await seedDraftInvoice();
    final result = await issue(IssueInvoiceParams(invoiceId: id));
    expect(result.isSuccess, isTrue);
    final value = result.valueOrNull!;
    expect(value.rateE4, 10000);
    expect(value.totalMinor, 1000);
    expect(value.totalBaseMinor, 1000);

    final invoice = await (db.select(db.invoices)..where((t) => t.id.equals(id))).getSingle();
    expect(invoice.status, InvoiceStatus.issued);
    expect(invoice.rateE4, 10000);
  });

  test('cannot edit items conceptually after issue (status guard)', () async {
    final id = await seedDraftInvoice();
    await issue(IssueInvoiceParams(invoiceId: id));
    final again = await issue(IssueInvoiceParams(invoiceId: id));
    expect(again.isFailure, isTrue);
    expect(again.failureOrNull?.code, 'invoice_not_editable');
  });

  test('RecordPayment with different currency and remaining', () async {
    final id = await seedDraftInvoice();
    await issue(IssueInvoiceParams(invoiceId: id));

    final syp = await (db.select(db.currencies)..where((t) => t.code.equals('SYP'))).getSingle();
    final now = DateTime.now().toUtc();
    // 15000 SYP / USD
    await db
        .into(db.exchangeRates)
        .insert(
          ExchangeRatesCompanion.insert(
            currencyId: syp.id,
            unitsPerUsdE4: 150000000,
            effectiveAt: now,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // Pay 7500 SYP → 0.50 USD = 50 minor
    final result = await pay(
      RecordPaymentParams(invoiceId: id, currencyId: syp.id, amountMinor: 7500, rateE4: 150000000),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull!.appliedMinor, 50);
    expect(result.valueOrNull!.remainingMinor, 950);
  });

  test('payment larger than remaining is rejected', () async {
    final id = await seedDraftInvoice();
    await issue(IssueInvoiceParams(invoiceId: id));
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();

    await pay(
      RecordPaymentParams(invoiceId: id, currencyId: usd.id, amountMinor: 400, rateE4: 10000),
    );
    final tooBig = await pay(
      RecordPaymentParams(invoiceId: id, currencyId: usd.id, amountMinor: 700, rateE4: 10000),
    );
    expect(tooBig.isFailure, isTrue);
    expect(tooBig.failureOrNull?.code, 'payment_overflow');
  });

  test('invoice paid in two currencies', () async {
    final id = await seedDraftInvoice();
    await issue(IssueInvoiceParams(invoiceId: id));

    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final syp = await (db.select(db.currencies)..where((t) => t.code.equals('SYP'))).getSingle();
    final now = DateTime.now().toUtc();
    await db
        .into(db.exchangeRates)
        .insert(
          ExchangeRatesCompanion.insert(
            currencyId: syp.id,
            unitsPerUsdE4: 150000000,
            effectiveAt: now,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final usdPay = await pay(
      RecordPaymentParams(invoiceId: id, currencyId: usd.id, amountMinor: 500, rateE4: 10000),
    );
    expect(usdPay.isSuccess, isTrue);
    expect(usdPay.valueOrNull!.remainingMinor, 500);

    // 7500 SYP → 50 USD cents applied
    final sypPay = await pay(
      RecordPaymentParams(invoiceId: id, currencyId: syp.id, amountMinor: 7500, rateE4: 150000000),
    );
    expect(sypPay.isSuccess, isTrue);
    expect(sypPay.valueOrNull!.appliedMinor, 50);
    expect(sypPay.valueOrNull!.remainingMinor, 450);

    final payments = await (db.select(db.payments)..where((t) => t.invoiceId.equals(id))).get();
    expect(payments.length, 2);
    expect(payments.map((p) => p.currencyId).toSet().length, 2);
  });

  test('payment without invoice is rejected', () async {
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final result = await pay(
      RecordPaymentParams(invoiceId: 999999, currencyId: usd.id, amountMinor: 100, rateE4: 10000),
    );
    expect(result.isFailure, isTrue);
    expect(result.failureOrNull?.code, 'not_found');
  });

  test('payment overflow rejected', () async {
    final id = await seedDraftInvoice();
    await issue(IssueInvoiceParams(invoiceId: id));
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();

    await pay(
      RecordPaymentParams(invoiceId: id, currencyId: usd.id, amountMinor: 1000, rateE4: 10000),
    );
    final overflow = await pay(
      RecordPaymentParams(invoiceId: id, currencyId: usd.id, amountMinor: 1, rateE4: 10000),
    );
    expect(overflow, isA<Err>());
    expect(overflow.failureOrNull?.code, 'payment_overflow');
  });
}
