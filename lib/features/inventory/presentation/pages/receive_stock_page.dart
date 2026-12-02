import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/receive_stock_usecase.dart';
import '../cubit/receive_stock_cubit.dart';

class ReceiveStockPage extends StatelessWidget {
  const ReceiveStockPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReceiveStockCubit(getIt<ReceiveStockUseCase>(), getIt<InventoryRepository>())
            ..loadDefaults(),
      child: _ReceiveStockView(productId: productId),
    );
  }
}

class _ReceiveStockView extends StatefulWidget {
  const _ReceiveStockView({required this.productId});
  final int productId;

  @override
  State<_ReceiveStockView> createState() => _ReceiveStockViewState();
}

class _ReceiveStockViewState extends State<_ReceiveStockView> {
  final _qty = TextEditingController(text: '1');
  final _cost = TextEditingController(text: '0');
  final _lot = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _expiry;

  @override
  void dispose() {
    _qty.dispose();
    _cost.dispose();
    _lot.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.receiveStock)),
      body: BlocConsumer<ReceiveStockCubit, ReceiveStockState>(
        listener: (context, state) {
          if (state.status.isFailed && state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              TextField(
                controller: _qty,
                decoration: const InputDecoration(labelText: ArStrings.quantity),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _cost,
                decoration: const InputDecoration(labelText: ArStrings.costPerUnitMinor),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _lot,
                decoration: const InputDecoration(labelText: ArStrings.lotNumber),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _expiry == null
                      ? ArStrings.expiryDate
                      : '${ArStrings.expiryDate}: ${_expiry!.toLocal().toString().split(' ').first}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    initialDate: DateTime.now().add(const Duration(days: 180)),
                  );
                  if (picked != null) setState(() => _expiry = picked);
                },
              ),
              TextField(
                controller: _notes,
                decoration: const InputDecoration(labelText: ArStrings.notes),
              ),
              const SizedBox(height: AppTheme.spacingL),
              FilledButton(
                onPressed: state.status.isLoading || state.currencyId == null
                    ? null
                    : () async {
                        final ok = await context.read<ReceiveStockCubit>().submit(
                          ReceiveStockParams(
                            productId: widget.productId,
                            qty: Quantity.tryParse(_qty.text, fallback: Quantity.one),
                            costMinor: int.tryParse(_cost.text.trim()) ?? 0,
                            costCurrencyId: state.currencyId!,
                            lotNumber: _lot.text.isEmpty ? null : _lot.text,
                            expiryDate: _expiry,
                            notes: _notes.text.isEmpty ? null : _notes.text,
                          ),
                        );
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
                          Navigator.of(context).pop(true);
                        }
                      },
                child: state.status.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(ArStrings.save),
              ),
            ],
          );
        },
      ),
    );
  }
}
