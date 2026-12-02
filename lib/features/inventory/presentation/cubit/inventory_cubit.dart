import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/build_shortage_share_text_usecase.dart';
import '../../domain/usecases/list_stock_overview_usecase.dart';

class InventoryState extends Equatable {
  const InventoryState({
    this.status = RequestStatus.init,
    this.items = const [],
    this.query = '',
    this.errorMessage,
    this.shareText,
  });

  final RequestStatus status;
  final List<ProductStockOverview> items;
  final String query;
  final String? errorMessage;
  final String? shareText;

  InventoryState copyWith({
    RequestStatus? status,
    List<ProductStockOverview>? items,
    String? query,
    String? errorMessage,
    String? shareText,
  }) {
    return InventoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      errorMessage: errorMessage,
      shareText: shareText,
    );
  }

  @override
  List<Object?> get props => [status, items, query, errorMessage, shareText];
}

class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit(this._listOverview, this._shortageText) : super(const InventoryState());

  final ListStockOverviewUseCase _listOverview;
  final BuildShortageShareTextUseCase _shortageText;

  Future<void> load({String? query}) async {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.loading, query: query ?? state.query));
    final result = await _listOverview(ListStockOverviewParams(query: query ?? state.query));
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
  }

  Future<void> prepareShareText() async {
    final result = await _shortageText(const NoParams());
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(errorMessage: f.message)),
      onSuccess: (text) => emit(state.copyWith(shareText: text)),
    );
  }
}
