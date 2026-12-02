import '../../../../core/errors/result.dart';

class IssueInvoiceParams {
  const IssueInvoiceParams({required this.invoiceId});
  final int invoiceId;
}

class IssueInvoiceResult {
  const IssueInvoiceResult({
    required this.invoiceId,
    required this.rateE4,
    required this.totalMinor,
    required this.totalBaseMinor,
  });

  final int invoiceId;
  final int rateE4;
  final int totalMinor;
  final int totalBaseMinor;
}

class RecordPaymentParams {
  const RecordPaymentParams({
    required this.invoiceId,
    required this.currencyId,
    required this.amountMinor,
    required this.rateE4,
    this.appliedMinor,
    this.method,
    this.notes,
    this.paidAt,
  });

  final int invoiceId;
  final int currencyId;
  final int amountMinor;
  final int rateE4;
  final int? appliedMinor;
  final String? method;
  final String? notes;
  final DateTime? paidAt;
}

class RecordPaymentResult {
  const RecordPaymentResult({
    required this.paymentId,
    required this.appliedMinor,
    required this.remainingMinor,
  });

  final int paymentId;
  final int appliedMinor;
  final int remainingMinor;
}

abstract class AccountingRepository {
  Future<Result<IssueInvoiceResult>> issueInvoice(IssueInvoiceParams params);
  Future<Result<RecordPaymentResult>> recordPayment(RecordPaymentParams params);
}
