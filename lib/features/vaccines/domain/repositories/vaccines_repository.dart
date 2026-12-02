import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/result.dart';

class GiveVaccineParams {
  const GiveVaccineParams({
    required this.patientId,
    required this.vaccineId,
    required this.givenAt,
    this.productId,
    this.qty = Quantity.one,
    this.visitId,
    this.lotNumber,
    this.notes,
    this.doseNumber = 1,
  });

  final int patientId;
  final int vaccineId;
  final DateTime givenAt;
  final int? productId;
  final Quantity qty;
  final int? visitId;
  final String? lotNumber;
  final String? notes;
  final int doseNumber;
}

class GiveVaccineResult {
  const GiveVaccineResult({
    required this.recordId,
    required this.nextDueDate,
    required this.reminderId,
  });

  final int recordId;
  final DateTime? nextDueDate;
  final int? reminderId;
}

abstract class VaccinesRepository {
  Future<Result<GiveVaccineResult>> giveVaccine(GiveVaccineParams params);
}
