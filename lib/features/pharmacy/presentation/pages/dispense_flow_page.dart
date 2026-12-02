import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../../visits/domain/repositories/visits_repository.dart';
import '../../../visits/domain/usecases/ensure_draft_invoice_for_visit_usecase.dart';
import '../../domain/usecases/check_allergy_conflict_usecase.dart';
import '../../domain/usecases/check_withdrawal_warning_usecase.dart';
import '../../domain/usecases/dispense_product_usecase.dart';
import '../cubit/dispense_flow_cubit.dart';

class DispenseFlowPage extends StatelessWidget {
  const DispenseFlowPage({
    super.key,
    required this.patientId,
    required this.ownerId,
    this.visitId,
    this.invoiceId,
  });

  final int patientId;
  final int ownerId;
  final int? visitId;
  final int? invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DispenseFlowCubit(
        checkAllergy: getIt<CheckAllergyConflictUseCase>(),
        checkWithdrawal: getIt<CheckWithdrawalWarningUseCase>(),
        dispenseProduct: getIt<DispenseProductUseCase>(),
      ),
      child: _DispenseFlowView(
        patientId: patientId,
        ownerId: ownerId,
        visitId: visitId,
        invoiceId: invoiceId,
      ),
    );
  }
}

class _DispenseFlowView extends StatefulWidget {
  const _DispenseFlowView({
    required this.patientId,
    required this.ownerId,
    required this.visitId,
    required this.invoiceId,
  });

  final int patientId;
  final int ownerId;
  final int? visitId;
  final int? invoiceId;

  @override
  State<_DispenseFlowView> createState() => _DispenseFlowViewState();
}

class _DispenseFlowViewState extends State<_DispenseFlowView> {
  final _productId = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _unitPrice = TextEditingController();
  final _invoiceId = TextEditingController();
  final _description = TextEditingController();
  bool _resolvingInvoice = false;

  @override
  void initState() {
    super.initState();
    if (widget.invoiceId != null) {
      _invoiceId.text = '${widget.invoiceId}';
    }
  }

  @override
  void dispose() {
    _productId.dispose();
    _qty.dispose();
    _unitPrice.dispose();
    _invoiceId.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<int?> _resolveInvoiceId() async {
    final existing = int.tryParse(_invoiceId.text.trim());
    if (existing != null) return existing;
    if (widget.visitId == null) return null;
    setState(() => _resolvingInvoice = true);
    final result = await getIt<EnsureDraftInvoiceForVisitUseCase>()(
      EnsureDraftInvoiceForVisitParams(visitId: widget.visitId!, ownerId: widget.ownerId),
    );
    if (!mounted) return null;
    setState(() => _resolvingInvoice = false);
    return result.fold(
      onFailure: (f) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
        return null;
      },
      onSuccess: (invoice) {
        _invoiceId.text = '${invoice.id}';
        return invoice.id;
      },
    );
  }

  Future<void> _check() async {
    final productId = int.tryParse(_productId.text.trim());
    if (productId == null) return;
    await context.read<DispenseFlowCubit>().runChecks(
      patientId: widget.patientId,
      productId: productId,
    );
  }

  Future<void> _dispense() async {
    final productId = int.tryParse(_productId.text.trim());
    final price = int.tryParse(_unitPrice.text.trim());
    if (productId == null || price == null) return;
    final invoiceId = await _resolveInvoiceId();
    if (invoiceId == null || !mounted) return;
    final qty = Quantity.tryParse(_qty.text.trim(), fallback: Quantity.one);
    final ok = await context.read<DispenseFlowCubit>().dispense(
      invoiceId: invoiceId,
      productId: productId,
      qty: qty,
      unitPriceMinor: price,
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.dispenseDrug)),
      body: BlocBuilder<DispenseFlowCubit, DispenseFlowState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              TextFormField(
                controller: _invoiceId,
                decoration: const InputDecoration(labelText: ArStrings.invoiceIdLabel),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _productId,
                decoration: const InputDecoration(labelText: ArStrings.productIdLabel),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _qty,
                decoration: const InputDecoration(labelText: ArStrings.quantity),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _unitPrice,
                decoration: const InputDecoration(labelText: ArStrings.unitPriceMinor),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: ArStrings.notes),
              ),
              const SizedBox(height: AppTheme.spacingL),
              OutlinedButton(
                onPressed: state.checkStatus.isLoading ? null : _check,
                child: state.checkStatus.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(ArStrings.checkWarnings),
              ),
              if (state.allergyConflicts.isNotEmpty) ...[
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  ArStrings.allergyWarning,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                for (final c in state.allergyConflicts)
                  Text('• ${c.product.nameAr} / ${c.allergy.allergen}'),
              ],
              if (state.withdrawalWarning != null) ...[
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  '${ArStrings.withdrawalWarning}: ${state.withdrawalWarning!.withdrawalPeriodDays}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (state.hasWarnings)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(ArStrings.proceedAnyway),
                  value: state.acknowledgedWarnings,
                  onChanged: (v) =>
                      context.read<DispenseFlowCubit>().acknowledgeWarnings(v ?? false),
                ),
              if (state.errorMessage != null && state.errorMessage != 'warnings') ...[
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppTheme.spacingXL),
              ElevatedButton(
                onPressed: state.dispenseStatus.isLoading || _resolvingInvoice ? null : _dispense,
                child: state.dispenseStatus.isLoading || _resolvingInvoice
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(ArStrings.confirmDispense),
              ),
            ],
          );
        },
      ),
    );
  }
}
