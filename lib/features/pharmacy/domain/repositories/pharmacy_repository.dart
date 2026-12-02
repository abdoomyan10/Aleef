import '../../../../core/database/app_database.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/errors/result.dart';

class DispenseProductParams {
  const DispenseProductParams({
    required this.invoiceId,
    required this.productId,
    required this.qty,
    required this.unitPriceMinor,
    this.description,
  });

  final int invoiceId;
  final int productId;
  final Quantity qty;
  final int unitPriceMinor;
  final String? description;
}

class DispenseProductResult {
  const DispenseProductResult({required this.invoiceItemId, required this.movementIds});

  final int invoiceItemId;
  final List<int> movementIds;
}

class SavePrescriptionItemParams {
  const SavePrescriptionItemParams({
    required this.productId,
    required this.qty,
    this.dosage,
    this.durationText,
    this.instructions,
  });

  final int productId;
  final Quantity qty;
  final String? dosage;
  final String? durationText;
  final String? instructions;
}

class SavePrescriptionParams {
  const SavePrescriptionParams({
    this.id,
    this.visitId,
    required this.patientId,
    required this.prescribedAt,
    this.notes,
    this.items = const [],
  });

  final int? id;
  final int? visitId;
  final int patientId;
  final DateTime prescribedAt;
  final String? notes;
  final List<SavePrescriptionItemParams> items;
}

class PrescriptionDetails {
  const PrescriptionDetails({required this.prescription, required this.items});

  final Prescription prescription;
  final List<PrescriptionItem> items;
}

class SavePrescriptionTemplateItemParams {
  const SavePrescriptionTemplateItemParams({
    this.productId,
    this.productNameHint,
    this.dosage,
    this.durationText,
    this.instructions,
    this.qty = Quantity.one,
  });

  final int? productId;
  final String? productNameHint;
  final String? dosage;
  final String? durationText;
  final String? instructions;
  final Quantity qty;
}

class SavePrescriptionTemplateParams {
  const SavePrescriptionTemplateParams({
    this.id,
    required this.nameAr,
    this.notes,
    this.items = const [],
  });

  final int? id;
  final String nameAr;
  final String? notes;
  final List<SavePrescriptionTemplateItemParams> items;
}

class PrescriptionTemplateDetails {
  const PrescriptionTemplateDetails({required this.template, required this.items});

  final PrescriptionTemplate template;
  final List<PrescriptionTemplateItem> items;
}

class CheckAllergyConflictParams {
  const CheckAllergyConflictParams({required this.patientId, required this.productId});

  final int patientId;
  final int productId;
}

class AllergyConflict {
  const AllergyConflict({required this.allergy, required this.product});

  final PatientAllergy allergy;
  final Product product;
}

class CheckWithdrawalWarningParams {
  const CheckWithdrawalWarningParams({required this.patientId, required this.productId});

  final int patientId;
  final int productId;
}

class WithdrawalWarning {
  const WithdrawalWarning({
    required this.patientId,
    required this.productId,
    required this.withdrawalPeriodDays,
  });

  final int patientId;
  final int productId;
  final int withdrawalPeriodDays;
}

abstract class PharmacyRepository {
  Future<Result<DispenseProductResult>> dispenseProduct(DispenseProductParams params);

  Future<Result<PrescriptionDetails>> savePrescription(SavePrescriptionParams params);
  Future<Result<PrescriptionDetails>> getPrescription(int id);
  Future<Result<List<Prescription>>> listPrescriptionsByPatient(int patientId);
  Future<Result<bool>> softDeletePrescription(int id);

  Future<Result<List<PrescriptionTemplateDetails>>> listPrescriptionTemplates();
  Future<Result<PrescriptionTemplateDetails>> savePrescriptionTemplate(
    SavePrescriptionTemplateParams params,
  );

  Future<Result<List<AllergyConflict>>> checkAllergyConflict(CheckAllergyConflictParams params);
  Future<Result<WithdrawalWarning?>> checkWithdrawalWarning(CheckWithdrawalWarningParams params);
}

class BatchAllocation {
  const BatchAllocation({required this.batchId, required this.qty, required this.costBaseMinor});

  final int batchId;
  final Quantity qty;
  final int costBaseMinor;
}
