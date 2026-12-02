/// Domain/data exceptions thrown inside transactions and mapped to [Failure].
class AppException implements Exception {
  AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}

class InsufficientStockException extends AppException {
  InsufficientStockException({
    required this.productId,
    required this.requestedScaled,
    required this.availableScaled,
  }) : super('المخزون غير كافٍ للمنتج #$productId', code: 'insufficient_stock');

  final int productId;
  final int requestedScaled;
  final int availableScaled;
}

class InvoiceNotEditableException extends AppException {
  InvoiceNotEditableException(this.invoiceId)
    : super('لا يمكن تعديل فاتورة صادرة أو ملغاة #$invoiceId', code: 'invoice_not_editable');

  final int invoiceId;
}

class PaymentOverflowException extends AppException {
  PaymentOverflowException()
    : super('مجموع الدفعات يتجاوز إجمالي الفاتورة', code: 'payment_overflow');
}

class NotFoundException extends AppException {
  NotFoundException(super.message) : super(code: 'not_found');
}
