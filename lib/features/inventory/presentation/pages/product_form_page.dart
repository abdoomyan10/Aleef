import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/get_product_usecase.dart';
import '../../domain/usecases/save_product_usecase.dart';
import '../cubit/product_form_cubit.dart';

class ProductFormPage extends StatelessWidget {
  const ProductFormPage({super.key, this.productId});

  final int? productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductFormCubit(getIt<GetProductUseCase>(), getIt<SaveProductUseCase>())
            ..load(productId),
      child: _ProductFormView(productId: productId),
    );
  }
}

class _ProductFormView extends StatefulWidget {
  const _ProductFormView({this.productId});
  final int? productId;

  @override
  State<_ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<_ProductFormView> {
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _category = TextEditingController();
  final _unit = TextEditingController(text: 'unit');
  final _pack = TextEditingController();
  final _sell = TextEditingController(text: '0');
  final _reorder = TextEditingController(text: '0');
  final _withdrawal = TextEditingController();
  final _dose = TextEditingController();
  final _conc = TextEditingController();
  final _notes = TextEditingController();
  var _requiresRx = false;
  var _isVaccine = false;
  var _filled = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _sku,
      _category,
      _unit,
      _pack,
      _sell,
      _reorder,
      _withdrawal,
      _dose,
      _conc,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fillFromState(ProductFormState state) {
    if (_filled || state.product == null) return;
    final p = state.product!;
    _name.text = p.nameAr;
    _sku.text = p.sku ?? '';
    _category.text = p.category ?? '';
    _unit.text = p.baseUnit;
    _pack.text = p.packSize == null ? '' : Quantity(p.packSize!).format();
    _sell.text = '${p.sellPriceMinor}';
    _reorder.text = Quantity(p.reorderLevelQty).format();
    _withdrawal.text = p.withdrawalPeriodDays?.toString() ?? '';
    _dose.text = p.doseMgPerKg?.toString() ?? '';
    _conc.text = p.concentrationMgPerMl?.toString() ?? '';
    _notes.text = p.notes ?? '';
    _requiresRx = p.requiresPrescription;
    _isVaccine = p.isVaccine;
    _filled = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId == null ? ArStrings.addProduct : ArStrings.editProduct),
      ),
      body: BlocConsumer<ProductFormCubit, ProductFormState>(
        listener: (context, state) {
          _fillFromState(state);
          if (state.saveStatus.isFailed && state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.loadStatus.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: ArStrings.productName),
              ),
              TextField(
                controller: _sku,
                decoration: const InputDecoration(labelText: ArStrings.sku),
              ),
              TextField(
                controller: _category,
                decoration: const InputDecoration(labelText: ArStrings.category),
              ),
              TextField(
                controller: _unit,
                decoration: const InputDecoration(labelText: ArStrings.baseUnit),
              ),
              TextField(
                controller: _pack,
                decoration: const InputDecoration(labelText: ArStrings.packSize),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _sell,
                decoration: const InputDecoration(labelText: ArStrings.sellPriceMinor),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _reorder,
                decoration: const InputDecoration(labelText: ArStrings.reorderLevel),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _withdrawal,
                decoration: const InputDecoration(labelText: ArStrings.withdrawalDays),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _dose,
                decoration: const InputDecoration(labelText: ArStrings.doseMgPerKg),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _conc,
                decoration: const InputDecoration(labelText: ArStrings.concentrationMgPerMl),
                keyboardType: TextInputType.number,
              ),
              SwitchListTile(
                title: const Text(ArStrings.requiresPrescription),
                value: _requiresRx,
                onChanged: (v) => setState(() => _requiresRx = v),
              ),
              SwitchListTile(
                title: const Text(ArStrings.isVaccine),
                value: _isVaccine,
                onChanged: (v) => setState(() => _isVaccine = v),
              ),
              TextField(
                controller: _notes,
                decoration: const InputDecoration(labelText: ArStrings.notes),
                maxLines: 2,
              ),
              const SizedBox(height: AppTheme.spacingL),
              FilledButton(
                onPressed: state.saveStatus.isLoading
                    ? null
                    : () async {
                        final ok = await context.read<ProductFormCubit>().save(
                          SaveProductParams(
                            id: widget.productId,
                            nameAr: _name.text,
                            sku: _sku.text.isEmpty ? null : _sku.text,
                            category: _category.text.isEmpty ? null : _category.text,
                            baseUnit: _unit.text.isEmpty ? 'unit' : _unit.text,
                            packSize: _pack.text.trim().isEmpty
                                ? null
                                : Quantity.tryParse(_pack.text),
                            sellPriceMinor: int.tryParse(_sell.text.trim()) ?? 0,
                            reorderLevelQty: Quantity.tryParse(_reorder.text).scaled,
                            withdrawalPeriodDays: int.tryParse(_withdrawal.text.trim()),
                            requiresPrescription: _requiresRx,
                            isVaccine: _isVaccine,
                            doseMgPerKg: double.tryParse(_dose.text.trim()),
                            concentrationMgPerMl: double.tryParse(_conc.text.trim()),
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
                child: state.saveStatus.isLoading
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
