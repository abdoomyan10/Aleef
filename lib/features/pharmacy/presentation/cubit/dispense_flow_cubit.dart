import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/quantity.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/pharmacy_repository.dart';
import '../../domain/usecases/check_allergy_conflict_usecase.dart';
import '../../domain/usecases/check_withdrawal_warning_usecase.dart';
import '../../domain/usecases/dispense_product_usecase.dart';

class DispenseFlowState extends Equatable {
  const DispenseFlowState({
    this.checkStatus = RequestStatus.init,
    this.dispenseStatus = RequestStatus.init,
    this.allergyConflicts = const [],
    this.withdrawalWarning,
    this.acknowledgedWarnings = false,
    this.errorMessage,
    this.result,
  });

  final RequestStatus checkStatus;
  final RequestStatus dispenseStatus;
  final List<AllergyConflict> allergyConflicts;
  final WithdrawalWarning? withdrawalWarning;
  final bool acknowledgedWarnings;
  final String? errorMessage;
  final DispenseProductResult? result;

  bool get hasWarnings => allergyConflicts.isNotEmpty || withdrawalWarning != null;

  DispenseFlowState copyWith({
    RequestStatus? checkStatus,
    RequestStatus? dispenseStatus,
    List<AllergyConflict>? allergyConflicts,
    WithdrawalWarning? withdrawalWarning,
    bool clearWithdrawal = false,
    bool? acknowledgedWarnings,
    String? errorMessage,
    DispenseProductResult? result,
  }) {
    return DispenseFlowState(
      checkStatus: checkStatus ?? this.checkStatus,
      dispenseStatus: dispenseStatus ?? this.dispenseStatus,
      allergyConflicts: allergyConflicts ?? this.allergyConflicts,
      withdrawalWarning: clearWithdrawal ? null : (withdrawalWarning ?? this.withdrawalWarning),
      acknowledgedWarnings: acknowledgedWarnings ?? this.acknowledgedWarnings,
      errorMessage: errorMessage,
      result: result ?? this.result,
    );
  }

  @override
  List<Object?> get props => [
    checkStatus,
    dispenseStatus,
    allergyConflicts,
    withdrawalWarning,
    acknowledgedWarnings,
    errorMessage,
    result,
  ];
}

class DispenseFlowCubit extends Cubit<DispenseFlowState> {
  DispenseFlowCubit({
    required CheckAllergyConflictUseCase checkAllergy,
    required CheckWithdrawalWarningUseCase checkWithdrawal,
    required DispenseProductUseCase dispenseProduct,
  }) : _checkAllergy = checkAllergy,
       _checkWithdrawal = checkWithdrawal,
       _dispenseProduct = dispenseProduct,
       super(const DispenseFlowState());

  final CheckAllergyConflictUseCase _checkAllergy;
  final CheckWithdrawalWarningUseCase _checkWithdrawal;
  final DispenseProductUseCase _dispenseProduct;

  void acknowledgeWarnings(bool value) {
    emit(state.copyWith(acknowledgedWarnings: value));
  }

  Future<void> runChecks({required int patientId, required int productId}) async {
    emit(
      state.copyWith(
        checkStatus: RequestStatus.loading,
        acknowledgedWarnings: false,
        clearWithdrawal: true,
        allergyConflicts: const [],
      ),
    );
    final allergy = await _checkAllergy(
      CheckAllergyConflictParams(patientId: patientId, productId: productId),
    );
    if (isClosed) return;
    final withdrawal = await _checkWithdrawal(
      CheckWithdrawalWarningParams(patientId: patientId, productId: productId),
    );
    if (isClosed) return;

    String? error;
    var conflicts = <AllergyConflict>[];
    WithdrawalWarning? warning;

    allergy.fold(onFailure: (f) => error = f.message, onSuccess: (list) => conflicts = list);
    if (error != null) {
      emit(state.copyWith(checkStatus: RequestStatus.failed, errorMessage: error));
      return;
    }
    withdrawal.fold(onFailure: (f) => error = f.message, onSuccess: (w) => warning = w);
    if (error != null) {
      emit(state.copyWith(checkStatus: RequestStatus.failed, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        checkStatus: RequestStatus.success,
        allergyConflicts: conflicts,
        withdrawalWarning: warning,
        clearWithdrawal: warning == null,
      ),
    );
  }

  Future<bool> dispense({
    required int invoiceId,
    required int productId,
    required Quantity qty,
    required int unitPriceMinor,
    String? description,
  }) async {
    if (state.dispenseStatus.isLoading) return false;
    if (state.hasWarnings && !state.acknowledgedWarnings) {
      emit(state.copyWith(errorMessage: 'warnings'));
      return false;
    }
    emit(state.copyWith(dispenseStatus: RequestStatus.loading));
    final result = await _dispenseProduct(
      DispenseProductParams(
        invoiceId: invoiceId,
        productId: productId,
        qty: qty,
        unitPriceMinor: unitPriceMinor,
        description: description,
      ),
    );
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(dispenseStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (r) {
        emit(state.copyWith(dispenseStatus: RequestStatus.success, result: r));
        return true;
      },
    );
  }
}
