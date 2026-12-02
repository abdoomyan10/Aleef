import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/list_prescription_templates_usecase.dart';
import '../../domain/usecases/save_prescription_usecase.dart';
import '../cubit/prescription_form_cubit.dart';

class PrescriptionFormPage extends StatelessWidget {
  const PrescriptionFormPage({super.key, required this.patientId, this.visitId});

  final int patientId;
  final int? visitId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrescriptionFormCubit(
        savePrescription: getIt<SavePrescriptionUseCase>(),
        listTemplates: getIt<ListPrescriptionTemplatesUseCase>(),
      )..loadTemplates(),
      child: _PrescriptionFormView(patientId: patientId, visitId: visitId),
    );
  }
}

class _PrescriptionFormView extends StatefulWidget {
  const _PrescriptionFormView({required this.patientId, required this.visitId});

  final int patientId;
  final int? visitId;

  @override
  State<_PrescriptionFormView> createState() => _PrescriptionFormViewState();
}

class _PrescriptionFormViewState extends State<_PrescriptionFormView> {
  final _notes = TextEditingController();
  final _productId = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _dosage = TextEditingController();
  final _duration = TextEditingController();
  final _instructions = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    _productId.dispose();
    _qty.dispose();
    _dosage.dispose();
    _duration.dispose();
    _instructions.dispose();
    super.dispose();
  }

  void _addLine() {
    final productId = int.tryParse(_productId.text.trim());
    if (productId == null) return;
    final qty = Quantity.tryParse(_qty.text.trim(), fallback: Quantity.one);
    context.read<PrescriptionFormCubit>().addItem(
      PrescriptionLineDraft(
        productId: productId,
        qty: qty,
        dosage: _dosage.text.trim().isEmpty ? null : _dosage.text.trim(),
        durationText: _duration.text.trim().isEmpty ? null : _duration.text.trim(),
        instructions: _instructions.text.trim().isEmpty ? null : _instructions.text.trim(),
      ),
    );
    _productId.clear();
    _qty.text = '1';
    _dosage.clear();
    _duration.clear();
    _instructions.clear();
  }

  Future<void> _save() async {
    final ok = await context.read<PrescriptionFormCubit>().save(
      patientId: widget.patientId,
      visitId: widget.visitId,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.prescription)),
      body: BlocBuilder<PrescriptionFormCubit, PrescriptionFormState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              if (state.templates.isNotEmpty)
                DropdownButtonFormField(
                  decoration: const InputDecoration(labelText: ArStrings.applyTemplate),
                  items: state.templates
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.template.nameAr)))
                      .toList(),
                  onChanged: (t) {
                    if (t != null) context.read<PrescriptionFormCubit>().applyTemplate(t);
                  },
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
                controller: _dosage,
                decoration: const InputDecoration(labelText: ArStrings.dosage),
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _duration,
                decoration: const InputDecoration(labelText: ArStrings.durationText),
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _instructions,
                decoration: const InputDecoration(labelText: ArStrings.instructions),
              ),
              const SizedBox(height: AppTheme.spacingM),
              OutlinedButton(onPressed: _addLine, child: const Text(ArStrings.addService)),
              const SizedBox(height: AppTheme.spacingL),
              ...List.generate(state.items.length, (index) {
                final item = state.items[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${ArStrings.productIdLabel}: ${item.productId}'),
                  subtitle: Text(
                    '${ArStrings.quantity}: ${item.qty.format()}'
                    '${item.dosage == null ? '' : ' · ${item.dosage}'}',
                  ),
                  trailing: IconButton(
                    tooltip: ArStrings.delete,
                    onPressed: () => context.read<PrescriptionFormCubit>().removeItemAt(index),
                    icon: const Icon(Icons.delete_outline),
                  ),
                );
              }),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: ArStrings.notes),
                maxLines: 2,
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppTheme.spacingXL),
              ElevatedButton(
                onPressed: state.saveStatus.isLoading ? null : _save,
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
