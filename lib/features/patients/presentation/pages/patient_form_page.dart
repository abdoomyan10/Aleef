import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/patients_repository.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../../domain/usecases/list_breeds_usecase.dart';
import '../../domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/save_patient_usecase.dart';
import '../cubit/patient_form_cubit.dart';

class PatientFormPage extends StatelessWidget {
  const PatientFormPage({super.key, required this.ownerId, this.patientId});

  final int ownerId;
  final int? patientId;

  @override
  Widget build(BuildContext context) {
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
  String? _sex;
  int? _breedId;
  HorseUsage? _usage;
  bool _hydrated = false;

  @override
  void dispose() {
    _name.dispose();
    _color.dispose();
    _microchip.dispose();
    _notes.dispose();
    _passport.dispose();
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
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.patientId != null;
    return Scaffold(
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
            return const Center(child: CircularProgressIndicator());
          }
          _hydrate(state);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: ArStrings.name),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? ArStrings.requiredField : null,
                ),
                const SizedBox(height: AppTheme.spacingM),
                DropdownButtonFormField<int>(
                  key: ValueKey('species-${state.selectedSpeciesId}'),
                  initialValue: state.selectedSpeciesId,
                  decoration: const InputDecoration(labelText: ArStrings.species),
                  items: state.species
                      .map((s) => DropdownMenuItem(value: s.id, child: Text(s.nameAr)))
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    context.read<PatientFormCubit>().selectSpecies(id);
                    setState(() => _breedId = null);
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
                DropdownButtonFormField<int>(
                  key: ValueKey('breed-$_breedId-${state.selectedSpeciesId}'),
                  initialValue: _breedId,
                  decoration: const InputDecoration(labelText: ArStrings.breed),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('—')),
                    ...state.breeds.map(
                      (b) => DropdownMenuItem(value: b.id, child: Text(b.nameAr)),
                    ),
                  ],
                  onChanged: (id) => setState(() => _breedId = id),
                ),
                const SizedBox(height: AppTheme.spacingM),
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
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _color,
                  decoration: const InputDecoration(labelText: ArStrings.color),
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _microchip,
                  decoration: const InputDecoration(labelText: ArStrings.microchip),
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _notes,
                  decoration: const InputDecoration(labelText: ArStrings.notes),
                  maxLines: 3,
                ),
                if (state.isEquineSelected) ...[
                  const SizedBox(height: AppTheme.spacingXL),
                  Text(ArStrings.equineFields, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    controller: _passport,
                    decoration: const InputDecoration(labelText: ArStrings.passportNo),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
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
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    state.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppTheme.spacingXL),
                ElevatedButton(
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
                              color: _color.text,
                              microchip: _microchip.text,
                              notes: _notes.text,
                              passportNo: _passport.text,
                              usage: _usage,
                            ),
                          );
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
            ),
          );
        },
      ),
    );
  }
}
