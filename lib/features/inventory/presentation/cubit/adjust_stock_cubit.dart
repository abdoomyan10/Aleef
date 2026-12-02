import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/adjust_stock_usecase.dart';

class AdjustStockState extends Equatable {
  const AdjustStockState({this.status = RequestStatus.init, this.errorMessage, this.result});

  final RequestStatus status;
  final String? errorMessage;
  final AdjustStockResult? result;

  AdjustStockState copyWith({
    RequestStatus? status,
    String? errorMessage,
    AdjustStockResult? result,
  }) {
    return AdjustStockState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      result: result ?? this.result,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, result];
}

class AdjustStockCubit extends Cubit<AdjustStockState> {
  AdjustStockCubit(this._adjust) : super(const AdjustStockState());

  final AdjustStockUseCase _adjust;

  Future<bool> submit(AdjustStockParams params) async {
    if (state.status.isLoading) return false;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _adjust(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (r) {
        emit(state.copyWith(status: RequestStatus.success, result: r));
        return true;
      },
    );
  }
}
