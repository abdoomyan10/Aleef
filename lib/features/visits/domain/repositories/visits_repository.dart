import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/result.dart';

class SaveVisitParams {
  const SaveVisitParams({
    this.id,
    required this.patientId,
    required this.ownerId,
    this.appointmentId,
    required this.kind,
    required this.visitedAt,
    this.chiefComplaint,
    this.examination,
    this.diagnosis,
    this.treatment,
    this.notes,
    this.weightGrams,
    this.attachmentPaths = const [],
    this.locationId,
    this.travelFeeMinor,
    this.travelFeeCurrencyId,
  });

  final int? id;
  final int patientId;
  final int ownerId;
  final int? appointmentId;
  final VisitKind kind;
  final DateTime visitedAt;
  final String? chiefComplaint;
  final String? examination;
  final String? diagnosis;
  final String? treatment;
  final String? notes;
  final int? weightGrams;
  final List<String> attachmentPaths;
  final int? locationId;
  final int? travelFeeMinor;
  final int? travelFeeCurrencyId;
}

class VisitDetails {
  const VisitDetails({required this.visit, required this.attachments});

  final Visit visit;
  final List<VisitAttachment> attachments;
}

class VisitTextSuggestion {
  const VisitTextSuggestion({
    this.chiefComplaint,
    this.examination,
    this.diagnosis,
    this.treatment,
  });

  final String? chiefComplaint;
  final String? examination;
  final String? diagnosis;
  final String? treatment;
}

class EnsureDraftInvoiceForVisitParams {
  const EnsureDraftInvoiceForVisitParams({required this.visitId, required this.ownerId});

  final int visitId;
  final int ownerId;
}

abstract class VisitsRepository {
  Future<Result<VisitDetails>> saveVisit(SaveVisitParams params);
  Future<Result<VisitDetails>> getVisit(int id);
  Future<Result<List<Visit>>> listPatientVisits(int patientId);
  Future<Result<List<PatientWeight>>> listPatientWeights(int patientId);
  Future<Result<VisitTextSuggestion>> suggestVisitText(int patientId);
  Future<Result<Invoice>> ensureDraftInvoiceForVisit(EnsureDraftInvoiceForVisitParams params);
}
