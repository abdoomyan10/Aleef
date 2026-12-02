import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/quantity.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/pharmacy_repository.dart';
import '../../domain/usecases/list_prescription_templates_usecase.dart';
import '../../domain/usecases/save_prescription_usecase.dart';

class PrescriptionLineDraft extends Equatable {
  const PrescriptionLineDraft({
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

  @override
  List<Object?> get props => [productId, qty, dosage, durationText, instructions];
}

class PrescriptionFormState extends Equatable {
  const PrescriptionFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.templates = const [],
    this.items = const [],
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final List<PrescriptionTemplateDetails> templates;
  final List<PrescriptionLineDraft> items;
  final String? errorMessage;

  PrescriptionFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    List<PrescriptionTemplateDetails>? templates,
    List<PrescriptionLineDraft>? items,
    String? errorMessage,
  }) {
    return PrescriptionFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      templates: templates ?? this.templates,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [loadStatus, saveStatus, templates, items, errorMessage];
}

class PrescriptionFormCubit extends Cubit<PrescriptionFormState> {
  PrescriptionFormCubit({
    required SavePrescriptionUseCase savePrescription,
    required ListPrescriptionTemplatesUseCase listTemplates,
  }) : _savePrescription = savePrescription,
       _listTemplates = listTemplates,
       super(const PrescriptionFormState());

  final SavePrescriptionUseCase _savePrescription;
  final ListPrescriptionTemplatesUseCase _listTemplates;

  Future<void> loadTemplates() async {
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final result = await _listTemplates(const NoParams());
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (templates) =>
          emit(state.copyWith(loadStatus: RequestStatus.success, templates: templates)),
    );
  }

  void addItem(PrescriptionLineDraft item) {
    emit(state.copyWith(items: [...state.items, item]));
  }

  void removeItemAt(int index) {
    final next = [...state.items]..removeAt(index);
    emit(state.copyWith(items: next));
  }

  void applyTemplate(PrescriptionTemplateDetails template) {
    final items = template.items
        .where((i) => i.productId != null)
        .map(
          (i) => PrescriptionLineDraft(
            productId: i.productId!,
            qty: Quantity(i.qty),
            dosage: i.dosage,
            durationText: i.durationText,
            instructions: i.instructions,
          ),
        )
        .toList();
    emit(state.copyWith(items: items));
  }

  Future<bool> save({required int patientId, int? visitId, String? notes}) async {
    if (state.saveStatus.isLoading) return false;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _savePrescription(
      SavePrescriptionParams(
        visitId: visitId,
        patientId: patientId,
        prescribedAt: DateTime.now(),
        notes: notes,
        items: state.items
            .map(
              (i) => SavePrescriptionItemParams(
                productId: i.productId,
                qty: i.qty,
                dosage: i.dosage,
                durationText: i.durationText,
                instructions: i.instructions,
              ),
            )
            .toList(),
      ),
    );
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (_) {
        emit(state.copyWith(saveStatus: RequestStatus.success));
        return true;
      },
    );
  }
}
