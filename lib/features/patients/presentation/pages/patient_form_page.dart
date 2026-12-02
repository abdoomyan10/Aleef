import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../../domain/patient_age.dart';
import '../../domain/repositories/patients_repository.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../../domain/usecases/list_breeds_usecase.dart';
import '../../domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/save_patient_usecase.dart';
import '../cubit/patient_form_cubit.dart';

class PatientFormPage extends StatelessWidget {
  const PatientFormPage({super.key, required this.ownerId, this.patientId, this.cubit});

  final int ownerId;
  final int? patientId;

  /// When set (tests), skips creating a cubit and does not call [load].
  final PatientFormCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(
        value: existing,
        child: _PatientFormView(ownerId: ownerId, patientId: patientId),
      );
    }
    return BlocProvider(
      create: (_) => PatientFormCubit(
        getPatient: getIt<GetPatientUseCase>(),
        savePatient: getIt<SavePatientUseCase>(),
        listSpecies: getIt<ListSpeciesUseCase>(),
        listBreeds: getIt<ListBreedsUseCase>(),
      )..load(patientId: patientId),
      child: _PatientFormView(ownerId: ownerId, patientId: patientId),
    );
  }
}

class _PatientFormView extends StatefulWidget {
  const _PatientFormView({required this.ownerId, required this.patientId});
  final int ownerId;
  final int? patientId;

  @override
  State<_PatientFormView> createState() => _PatientFormViewState();
}

class _PatientFormViewState extends State<_PatientFormView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _microchip = TextEditingController();
  final _notes = TextEditingController();
  final _passport = TextEditingController();
  final _breedSearch = TextEditingController();
  final _approxYears = TextEditingController();
  final _approxMonths = TextEditingController();
  String? _sex;
  int? _breedId;
  HorseUsage? _usage;
  DateTime? _birthDate;
  var _hydrated = false;
  var _basicOpen = true;
  var _detailsOpen = true;
  var _useApproxAge = false;

  @override
  void dispose() {
    _name.dispose();
    _color.dispose();
    _microchip.dispose();
    _notes.dispose();
    _passport.dispose();
    _breedSearch.dispose();
    _approxYears.dispose();
    _approxMonths.dispose();
    super.dispose();
  }

  void _hydrate(PatientFormState state) {
    if (_hydrated || state.details == null) return;
    _hydrated = true;
    final p = state.details!.patient;
    _name.text = p.name;
    _color.text = p.color ?? '';
    _microchip.text = p.microchip ?? '';
    _notes.text = p.notes ?? '';
    _passport.text = p.passportNo ?? '';
    _sex = p.sex;
    _breedId = p.breedId;
    _usage = p.usage;
    _birthDate = p.birthDate;
  }

  List<Breed> _filteredBreeds(PatientFormState state) {
    final q = _breedSearch.text.trim().toLowerCase();
    if (q.isEmpty) return state.breeds;
    return state.breeds.where((b) => b.nameAr.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isEdit = widget.patientId != null;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(title: Text(isEdit ? ArStrings.editPatient : ArStrings.addPatient)),
      body: BlocConsumer<PatientFormCubit, PatientFormState>(
        listener: (context, state) {
          if (state.saveStatus.isSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          if (state.loadStatus.isLoading) {
            return Padding(
              padding: EdgeInsets.all(tokens.spacingL),
              child: Column(
                children: [
                  SkeletonBox(height: 80.h, borderRadius: tokens.radiusCard),
                  SizedBox(height: tokens.spacingM),
                  SkeletonBox(height: 120.h, borderRadius: tokens.radiusCard),
                ],
              ),
            );
          }
          _hydrate(state);
          final breeds = _filteredBreeds(state);
          return Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.all(tokens.spacingL),
                    children: [
                      _CollapsibleSection(
                        title: ArStrings.sectionBasic,
                        open: _basicOpen,
                        onToggle: () => setState(() => _basicOpen = !_basicOpen),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: _name,
                              label: ArStrings.name,
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? ArStrings.requiredField : null,
                            ),
                            SizedBox(height: tokens.spacingM),
                            Text(ArStrings.species, style: Theme.of(context).textTheme.labelLarge),
                            SizedBox(height: tokens.spacingS),
                            _SpeciesPicker(
                              species: state.species,
                              selectedId: state.selectedSpeciesId,
                              onSelect: (id) {
                                context.read<PatientFormCubit>().selectSpecies(id);
                                setState(() => _breedId = null);
                              },
                            ),
                            if (state.isEquineSelected) ...[
                              SizedBox(height: tokens.spacingM),
                              Text(
                                ArStrings.sectionEquine,
                                key: const Key('equine-section'),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              SizedBox(height: tokens.spacingS),
                              AppTextField(controller: _passport, label: ArStrings.passportNo),
                              SizedBox(height: tokens.spacingM),
                              DropdownButtonFormField<HorseUsage>(
                                key: ValueKey('usage-$_usage'),
                                initialValue: _usage,
                                decoration: const InputDecoration(labelText: ArStrings.usage),
                                items: HorseUsage.values
                                    .map((u) => DropdownMenuItem(value: u, child: Text(u.name)))
                                    .toList(),
                                onChanged: (v) => setState(() => _usage = v),
                              ),
                            ],
                            SizedBox(height: tokens.spacingM),
                            AppTextField(
                              controller: _breedSearch,
                              label: ArStrings.breed,
                              hint: ArStrings.searchHint,
                              onChanged: (_) => setState(() {}),
                            ),
                            SizedBox(height: tokens.spacingS),
                            DropdownButtonFormField<int>(
                              key: ValueKey('breed-$_breedId-${state.selectedSpeciesId}'),
                              initialValue: breeds.any((b) => b.id == _breedId) ? _breedId : null,
                              decoration: const InputDecoration(labelText: ArStrings.breed),
                              items: [
                                const DropdownMenuItem(value: null, child: Text('—')),
                                ...breeds.map(
                                  (b) => DropdownMenuItem(value: b.id, child: Text(b.nameAr)),
                                ),
                              ],
                              onChanged: (id) => setState(() => _breedId = id),
                            ),
                            SizedBox(height: tokens.spacingM),
                            DropdownButtonFormField<String>(
                              key: ValueKey('sex-$_sex'),
                              initialValue: _sex,
                              decoration: const InputDecoration(labelText: ArStrings.sex),
                              items: const [
                                DropdownMenuItem(value: null, child: Text('—')),
                                DropdownMenuItem(value: 'male', child: Text(ArStrings.male)),
                                DropdownMenuItem(value: 'female', child: Text(ArStrings.female)),
                              ],
                              onChanged: (v) => setState(() => _sex = v),
                            ),
                            SizedBox(height: tokens.spacingM),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(ArStrings.approximateAge),
                              value: _useApproxAge,
                              onChanged: (v) => setState(() => _useApproxAge = v),
                            ),
                            if (_useApproxAge) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _approxYears,
                                      label: ArStrings.yearsLabel,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => _applyApproxAge(),
                                    ),
                                  ),
                                  SizedBox(width: tokens.spacingM),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _approxMonths,
                                      label: ArStrings.monthsLabel,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => _applyApproxAge(),
                                    ),
                                  ),
                                ],
                              ),
                            ] else
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  _birthDate == null
                                      ? ArStrings.birthDate
                                      : '${ArStrings.birthDate}: ${DateFormat('yyyy-MM-dd').format(_birthDate!)}',
                                ),
                                trailing: const Icon(Icons.calendar_month_outlined),
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _birthDate ?? DateTime.now(),
                                    firstDate: DateTime(1990),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) setState(() => _birthDate = picked);
                                },
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: tokens.spacingM),
                      _CollapsibleSection(
                        title: ArStrings.sectionDetails,
                        open: _detailsOpen,
                        onToggle: () => setState(() => _detailsOpen = !_detailsOpen),
                        child: Column(
                          children: [
                            AppTextField(controller: _color, label: ArStrings.color),
                            SizedBox(height: tokens.spacingM),
                            AppTextField(controller: _microchip, label: ArStrings.microchip),
                            SizedBox(height: tokens.spacingM),
                            AppTextField(controller: _notes, label: ArStrings.notes, maxLines: 3),
                          ],
                        ),
                      ),
                      if (state.errorMessage != null) ...[
                        SizedBox(height: tokens.spacingM),
                        Text(state.errorMessage!, style: TextStyle(color: tokens.error)),
                      ],
                      SizedBox(height: tokens.spacingXXXL),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.spacingL,
                    tokens.spacingS,
                    tokens.spacingL,
                    tokens.spacingL,
                  ),
                  child: GradientButton(
                    label: ArStrings.save,
                    isLoading: state.saveStatus.isLoading,
                    onPressed: state.saveStatus.isLoading
                        ? null
                        : () {
                            if (!(_formKey.currentState?.validate() ?? false)) return;
                            final speciesId = state.selectedSpeciesId;
                            if (speciesId == null) return;
                            context.read<PatientFormCubit>().save(
                              SavePatientParams(
                                id: widget.patientId,
                                ownerId: widget.ownerId,
                                speciesId: speciesId,
                                breedId: _breedId,
                                name: _name.text,
                                sex: _sex,
                                birthDate: _birthDate,
                                color: _color.text,
                                microchip: _microchip.text,
                                notes: _notes.text,
                                passportNo: _passport.text,
                                usage: _usage,
                              ),
                            );
                          },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _applyApproxAge() {
    final years = int.tryParse(_approxYears.text.trim()) ?? 0;
    final months = int.tryParse(_approxMonths.text.trim()) ?? 0;
    setState(() {
      _birthDate = PatientAge.approximateBirthDate(years: years, months: months);
    });
  }
}

class _CollapsibleSection extends StatelessWidget {
  const _CollapsibleSection({
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.surface,
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacingL),
        child: Column(
          children: [
            InkWell(
              onTap: onToggle,
              child: Row(
                children: [
                  Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                  Icon(open ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
            if (open) ...[SizedBox(height: tokens.spacingM), child],
          ],
        ),
      ),
    );
  }
}

class _SpeciesPicker extends StatelessWidget {
  const _SpeciesPicker({required this.species, required this.selectedId, required this.onSelect});

  final List<SpeciesRow> species;
  final int? selectedId;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Wrap(
      spacing: tokens.spacingS,
      runSpacing: tokens.spacingS,
      children: [
        for (final s in species)
          _SpeciesChip(species: s, selected: selectedId == s.id, onTap: () => onSelect(s.id)),
      ],
    );
  }
}

class _SpeciesChip extends StatelessWidget {
  const _SpeciesChip({required this.species, required this.selected, required this.onTap});

  final SpeciesRow species;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: selected ? tokens.primary.withValues(alpha: 0.12) : tokens.surfaceHigh,
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: SizedBox(
          width: 88.w,
          child: Padding(
            padding: EdgeInsets.all(tokens.spacingS),
            child: Column(
              children: [
                SpeciesAvatar(speciesName: species.nameAr, isEquine: species.isEquine, size: 40),
                SizedBox(height: tokens.spacingXS),
                Text(
                  species.nameAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? tokens.primary : tokens.text,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
