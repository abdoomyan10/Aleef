import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/list_suppliers_usecase.dart';
import '../../domain/usecases/save_supplier_usecase.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SuppliersCubit(getIt<ListSuppliersUseCase>(), getIt<SaveSupplierUseCase>())..load(),
      child: const _SuppliersView(),
    );
  }
}

class SuppliersState extends Equatable {
  const SuppliersState({
    this.status = RequestStatus.init,
    this.items = const [],
    this.errorMessage,
  });

  final RequestStatus status;
  final List<Supplier> items;
  final String? errorMessage;

  SuppliersState copyWith({RequestStatus? status, List<Supplier>? items, String? errorMessage}) {
    return SuppliersState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}

class SuppliersCubit extends Cubit<SuppliersState> {
  SuppliersCubit(this._list, this._save) : super(const SuppliersState());

  final ListSuppliersUseCase _list;
  final SaveSupplierUseCase _save;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _list(const ListSuppliersParams());
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
  }

  Future<bool> save(SaveSupplierParams params) async {
    final result = await _save(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
      onSuccess: (_) async {
        await load();
        return true;
      },
    );
  }
}

class _SuppliersView extends StatelessWidget {
  const _SuppliersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.suppliers)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<SuppliersCubit, SuppliersState>(
        builder: (context, state) {
          if (state.status.isLoading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.items.isEmpty) {
            return const Center(child: Text(ArStrings.emptySuppliers));
          }
          return ListView.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final s = state.items[i];
              return ListTile(
                title: Text(s.name),
                subtitle: s.phone == null ? null : Text(s.phone!),
                onTap: () => _showForm(context, existing: s),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showForm(BuildContext context, {Supplier? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? ArStrings.addSupplier : ArStrings.editSupplier),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: ArStrings.name),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: ArStrings.phone),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(ArStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(ArStrings.save),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<SuppliersCubit>().save(
        SaveSupplierParams(
          id: existing?.id,
          name: name.text,
          phone: phone.text.isEmpty ? null : phone.text,
        ),
      );
    }
    name.dispose();
    phone.dispose();
  }
}
