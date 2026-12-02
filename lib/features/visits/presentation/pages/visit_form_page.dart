import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/visits_repository.dart';
import '../../domain/usecases/get_visit_usecase.dart';
import '../../domain/usecases/save_visit_usecase.dart';
import '../../domain/usecases/suggest_visit_text_usecase.dart';
import '../cubit/visit_form_cubit.dart';

class VisitFormPage extends StatelessWidget {
  const VisitFormPage({
    super.key,
    required this.patientId,
    required this.ownerId,
    this.visitId,
    this.appointmentId,
    this.isEquine = false,
  });

  final int patientId;
  final int ownerId;
  final int? visitId;
  final int? appointmentId;
  final bool isEquine;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VisitFormCubit(
        saveVisit: getIt<SaveVisitUseCase>(),
        getVisit: getIt<GetVisitUseCase>(),
        suggestVisitText: getIt<SuggestVisitTextUseCase>(),
      )..load(visitId),
      child: _VisitFormView(
        patientId: patientId,
        ownerId: ownerId,
        visitId: visitId,
        appointmentId: appointmentId,
        isEquine: isEquine,
      ),
    );
  }
}

class _VisitFormView extends StatefulWidget {
  const _VisitFormView({
    required this.patientId,
    required this.ownerId,
    required this.visitId,
    required this.appointmentId,
    required this.isEquine,
  });

  final int patientId;
  final int ownerId;
  final int? visitId;
  final int? appointmentId;
  final bool isEquine;

  @override
  State<_VisitFormView> createState() => _VisitFormViewState();
}

class _VisitFormViewState extends State<_VisitFormView> {
  final _formKey = GlobalKey<FormState>();
  final _complaint = TextEditingController();
  final _examination = TextEditingController();
  final _diagnosis = TextEditingController();
  final _treatment = TextEditingController();
  final _notes = TextEditingController();
  final _weightKg = TextEditingController();
  final _travelFee = TextEditingController();
  final _locationId = TextEditingController();
  final _kind = ValueNotifier(VisitKind.clinic);
  bool _hydrated = false;
  DateTime _visitedAt = DateTime.now();

  @override
  void dispose() {
    _complaint.dispose();
    _examination.dispose();
    _diagnosis.dispose();
    _treatment.dispose();
    _notes.dispose();
    _weightKg.dispose();
    _travelFee.dispose();
    _locationId.dispose();
    _kind.dispose();
    super.dispose();
  }

  void _hydrate(VisitFormState state) {
    if (_hydrated || state.details == null) return;
    _hydrated = true;
    final v = state.details!.visit;
    _complaint.text = v.chiefComplaint ?? '';
    _examination.text = v.examination ?? '';
    _diagnosis.text = v.diagnosis ?? '';
    _treatment.text = v.treatment ?? '';
    _notes.text = v.notes ?? '';
    _kind.value = v.kind;
    _visitedAt = v.visitedAt.toLocal();
    if (v.locationId != null) _locationId.text = '${v.locationId}';
    if (v.travelFeeMinor != null) _travelFee.text = '${v.travelFeeMinor}';
  }

  void _applySuggestion(VisitFormState state) {
    final s = state.suggestion;
    if (s == null) return;
    if (s.chiefComplaint != null) _complaint.text = s.chiefComplaint!;
    if (s.examination != null) _examination.text = s.examination!;
    if (s.diagnosis != null) _diagnosis.text = s.diagnosis!;
    if (s.treatment != null) _treatment.text = s.treatment!;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final kg = double.tryParse(_weightKg.text.trim().replaceAll(',', '.'));
    final grams = kg == null ? null : (kg * 1000).round();
    final travel = int.tryParse(_travelFee.text.trim());
    final loc = int.tryParse(_locationId.text.trim());
    final ok = await context.read<VisitFormCubit>().save(
      SaveVisitParams(
        id: widget.visitId,
        patientId: widget.patientId,
        ownerId: widget.ownerId,
        appointmentId: widget.appointmentId,
        kind: _kind.value,
        visitedAt: _visitedAt,
        chiefComplaint: _complaint.text.trim().isEmpty ? null : _complaint.text.trim(),
        examination: _examination.text.trim().isEmpty ? null : _examination.text.trim(),
        diagnosis: _diagnosis.text.trim().isEmpty ? null : _diagnosis.text.trim(),
        treatment: _treatment.text.trim().isEmpty ? null : _treatment.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        weightGrams: grams,
        locationId: loc,
        travelFeeMinor: travel,
      ),
    );
    if (ok && mounted) {
      final id = context.read<VisitFormCubit>().state.details?.visit.id;
      Navigator.of(context).pop(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.visitId == null ? ArStrings.addVisit : ArStrings.visitDetails),
        actions: [
          TextButton(
            onPressed: () => context.read<VisitFormCubit>().suggest(widget.patientId),
            child: const Text(ArStrings.suggestFromPrevious),
          ),
        ],
      ),
      body: BlocConsumer<VisitFormCubit, VisitFormState>(
        listenWhen: (p, c) => p.suggestion != c.suggestion && c.suggestion != null,
        listener: (context, state) => _applySuggestion(state),
        builder: (context, state) {
          if (state.loadStatus.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          _hydrate(state);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              children: [
                ValueListenableBuilder(
                  valueListenable: _kind,
                  builder: (context, kind, _) {
                    return DropdownButtonFormField<VisitKind>(
                      key: ValueKey(kind),
                      initialValue: kind,
                      decoration: const InputDecoration(labelText: ArStrings.visitKind),
                      items: [
                        const DropdownMenuItem(
                          value: VisitKind.clinic,
                          child: Text(ArStrings.clinicVisit),
                        ),
                        if (widget.isEquine)
                          const DropdownMenuItem(
                            value: VisitKind.field,
                            child: Text(ArStrings.fieldVisit),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) _kind.value = v;
                      },
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _complaint,
                  decoration: const InputDecoration(labelText: ArStrings.chiefComplaint),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _examination,
                  decoration: const InputDecoration(labelText: ArStrings.examination),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _diagnosis,
                  decoration: const InputDecoration(labelText: ArStrings.diagnosis),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _treatment,
                  decoration: const InputDecoration(labelText: ArStrings.treatment),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _weightKg,
                  decoration: const InputDecoration(labelText: ArStrings.weightKg),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                ValueListenableBuilder(
                  valueListenable: _kind,
                  builder: (context, kind, _) {
                    if (kind != VisitKind.field) return const SizedBox.shrink();
                    return Column(
                      children: [
                        const SizedBox(height: AppTheme.spacingM),
                        TextFormField(
                          controller: _locationId,
                          decoration: const InputDecoration(labelText: ArStrings.locationIdLabel),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                        TextFormField(
                          controller: _travelFee,
                          decoration: const InputDecoration(labelText: ArStrings.travelFee),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _notes,
                  decoration: const InputDecoration(labelText: ArStrings.notes),
                  maxLines: 3,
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
                  onPressed: state.saveStatus.isLoading ? null : _submit,
                  child: state.saveStatus.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(ArStrings.save),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
