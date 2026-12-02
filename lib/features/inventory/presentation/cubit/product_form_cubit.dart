import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/get_product_usecase.dart';
import '../../domain/usecases/save_product_usecase.dart';

class ProductFormState extends Equatable {
  const ProductFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.product,
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final Product? product;
  final String? errorMessage;

  ProductFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    Product? product,
    String? errorMessage,
  }) {
    return ProductFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      product: product ?? this.product,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [loadStatus, saveStatus, product, errorMessage];
}

class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit(this._getProduct, this._saveProduct) : super(const ProductFormState());

  final GetProductUseCase _getProduct;
  final SaveProductUseCase _saveProduct;

  Future<void> load(int? id) async {
    if (id == null) {
      emit(state.copyWith(loadStatus: RequestStatus.success));
      return;
    }
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final result = await _getProduct(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (p) => emit(state.copyWith(loadStatus: RequestStatus.success, product: p)),
    );
  }

  Future<bool> save(SaveProductParams params) async {
    if (state.saveStatus.isLoading) return false;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _saveProduct(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (p) {
        emit(state.copyWith(saveStatus: RequestStatus.success, product: p));
        return true;
      },
    );
  }
}
