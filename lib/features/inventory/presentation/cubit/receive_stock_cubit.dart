import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/receive_stock_usecase.dart';

class ReceiveStockState extends Equatable {
  const ReceiveStockState({
    this.status = RequestStatus.init,
    this.errorMessage,
    this.result,
    this.currencyId,
  });

  final RequestStatus status;
  final String? errorMessage;
  final ReceiveStockResult? result;
  final int? currencyId;

  ReceiveStockState copyWith({
    RequestStatus? status,
    String? errorMessage,
    ReceiveStockResult? result,
    int? currencyId,
  }) {
    return ReceiveStockState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      result: result ?? this.result,
      currencyId: currencyId ?? this.currencyId,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, result, currencyId];
}

class ReceiveStockCubit extends Cubit<ReceiveStockState> {
  ReceiveStockCubit(this._receive, this._repository) : super(const ReceiveStockState());

  final ReceiveStockUseCase _receive;
  final InventoryRepository _repository;

  Future<void> loadDefaults() async {
    final result = await _repository.getBaseCurrencyId();
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(errorMessage: f.message)),
      onSuccess: (id) => emit(state.copyWith(currencyId: id)),
    );
  }

  Future<bool> submit(ReceiveStockParams params) async {
    if (state.status.isLoading) return false;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _receive(params);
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
