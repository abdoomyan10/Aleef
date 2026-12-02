import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/list_product_movements_usecase.dart';

class ProductMovementsPage extends StatelessWidget {
  const ProductMovementsPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductMovementsCubit(getIt<ListProductMovementsUseCase>())..load(productId),
      child: const _MovementsView(),
    );
  }
}

class ProductMovementsState extends Equatable {
  const ProductMovementsState({
    this.status = RequestStatus.init,
    this.items = const [],
    this.errorMessage,
  });

  final RequestStatus status;
  final List<StockMovement> items;
  final String? errorMessage;

  ProductMovementsState copyWith({
    RequestStatus? status,
    List<StockMovement>? items,
    String? errorMessage,
  }) {
    return ProductMovementsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}

class ProductMovementsCubit extends Cubit<ProductMovementsState> {
  ProductMovementsCubit(this._list) : super(const ProductMovementsState());

  final ListProductMovementsUseCase _list;

  Future<void> load(int productId) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _list(productId);
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
  }
}

class _MovementsView extends StatelessWidget {
  const _MovementsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.stockMovements)),
      body: BlocBuilder<ProductMovementsCubit, ProductMovementsState>(
        builder: (context, state) {
          if (state.status.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status.isFailed) {
            return Center(child: Text(state.errorMessage ?? ArStrings.errorGeneric));
          }
          if (state.items.isEmpty) {
            return const Center(child: Text(ArStrings.emptyMovements));
          }
          return ListView.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final m = state.items[i];
              return ListTile(
                title: Text('${m.type.name} — ${Quantity(m.qtyDelta).format()}'),
                subtitle: Text(m.notes ?? '#${m.id}'),
                trailing: Text(m.createdAt.toLocal().toString().split('.').first),
              );
            },
          );
        },
      ),
    );
  }
}
