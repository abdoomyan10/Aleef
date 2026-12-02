import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/adjust_stock_usecase.dart';
import '../../domain/usecases/list_stock_overview_usecase.dart';
import '../cubit/adjust_stock_cubit.dart';

class AdjustStockPage extends StatelessWidget {
  const AdjustStockPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdjustStockCubit(getIt<AdjustStockUseCase>()),
      child: _AdjustStockView(productId: productId),
    );
  }
}

class _AdjustStockView extends StatefulWidget {
  const _AdjustStockView({required this.productId});
  final int productId;

  @override
  State<_AdjustStockView> createState() => _AdjustStockViewState();
}

class _AdjustStockViewState extends State<_AdjustStockView> {
  final _counted = TextEditingController();
  final _reason = TextEditingController();
  var _asWaste = false;
  int? _batchId;
  List<StockBatchOverview> _batches = const [];

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  Future<void> _loadBatches() async {
    final result = await getIt<ListStockOverviewUseCase>()(
      const ListStockOverviewParams(query: null),
    );
    result.fold(
      onFailure: (_) {},
      onSuccess: (items) {
        final match = items.where((e) => e.product.id == widget.productId);
        if (match.isEmpty || !mounted) return;
        setState(() {
          _batches = match.first.batches;
          if (_batches.isNotEmpty) {
            _batchId = _batches.first.batch.id;
            _counted.text = Quantity(_batches.first.batch.qtyRemaining).format();
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _counted.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_asWaste ? ArStrings.wasteStock : ArStrings.adjustStock)),
      body: BlocConsumer<AdjustStockCubit, AdjustStockState>(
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
              DropdownButtonFormField<int>(
                key: ValueKey(_batchId),
                initialValue: _batchId,
                decoration: const InputDecoration(labelText: ArStrings.batch),
                items: [
                  for (final b in _batches)
                    DropdownMenuItem(
                      value: b.batch.id,
                      child: Text('#${b.batch.id} — ${Quantity(b.batch.qtyRemaining).format()}'),
                    ),
                ],
                onChanged: (v) {
                  setState(() {
                    _batchId = v;
                    final batch = _batches.where((e) => e.batch.id == v).firstOrNull;
                    if (batch != null) {
                      _counted.text = Quantity(batch.batch.qtyRemaining).format();
                    }
                  });
                },
              ),
              TextField(
                controller: _counted,
                decoration: const InputDecoration(labelText: ArStrings.countedQty),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _reason,
                decoration: const InputDecoration(labelText: ArStrings.adjustReason),
              ),
              SwitchListTile(
                title: const Text(ArStrings.wasteStock),
                value: _asWaste,
                onChanged: (v) => setState(() => _asWaste = v),
              ),
              const SizedBox(height: AppTheme.spacingL),
              FilledButton(
                onPressed: state.status.isLoading || _batchId == null
                    ? null
                    : () async {
                        final ok = await context.read<AdjustStockCubit>().submit(
                          AdjustStockParams(
                            productId: widget.productId,
                            batchId: _batchId!,
                            countedQty: Quantity.tryParse(_counted.text),
                            reason: _reason.text,
                            asWaste: _asWaste,
                          ),
                        );
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
                          Navigator.of(context).pop(true);
                        }
                      },
                child: const Text(ArStrings.save),
              ),
            ],
          );
        },
      ),
    );
  }
}
