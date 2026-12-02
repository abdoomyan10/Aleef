import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../../owners/domain/usecases/list_owners_usecase.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../domain/recurrence.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/check_appointment_conflict_usecase.dart';
import '../../domain/usecases/get_appointment_usecase.dart';
import '../../domain/usecases/save_appointment_usecase.dart';
import '../cubit/appointment_form_cubit.dart';
import '../widgets/appointment_card.dart';
import '../widgets/searchable_entity_picker.dart';

class AppointmentFormPage extends StatelessWidget {
  const AppointmentFormPage({
    super.key,
    this.appointmentId,
    this.patientId,
    this.ownerId,
    this.locationId,
    this.cubit,
  });

  final int? appointmentId;
  final int? patientId;
  final int? ownerId;
  final int? locationId;

  /// When set (tests), skips creating a new cubit and does not call [load].
  final AppointmentFormCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(
        value: existing,
        child: _AppointmentFormView(
          appointmentId: appointmentId,
          patientId: patientId,
          ownerId: ownerId,
          locationId: locationId,
        ),
      );
    }
    return BlocProvider(
      create: (_) => AppointmentFormCubit(
        getAppointment: getIt<GetAppointmentUseCase>(),
        saveAppointment: getIt<SaveAppointmentUseCase>(),
        checkConflict: getIt<CheckAppointmentConflictUseCase>(),
        listOwners: getIt<ListOwnersUseCase>(),
        listPatientsByOwner: getIt<ListPatientsByOwnerUseCase>(),
      )..load(appointmentId: appointmentId, initialOwnerId: ownerId, initialPatientId: patientId),
      child: _AppointmentFormView(
        appointmentId: appointmentId,
        patientId: patientId,
        ownerId: ownerId,
        locationId: locationId,
      ),
    );
  }
}

class _AppointmentFormView extends StatefulWidget {
  const _AppointmentFormView({this.appointmentId, this.patientId, this.ownerId, this.locationId});

  final int? appointmentId;
  final int? patientId;
  final int? ownerId;
  final int? locationId;

  @override
  State<_AppointmentFormView> createState() => _AppointmentFormViewState();
}

class _AppointmentFormViewState extends State<_AppointmentFormView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _locationId = TextEditingController();
  final _interval = TextEditingController(text: '1');

  final _type = ValueNotifier(AppointmentType.checkup);
  final _recurrence = ValueNotifier<RecurrenceFreq?>(null);
  DateTime _startAt = DateTime.now();
  DateTime? _endAt;
  DateTime _until = DateTime.now().add(const Duration(days: 30));
  var _hydrated = false;
  var _submitted = false;

  bool get _isEdit => widget.appointmentId != null;

  @override
  void initState() {
    super.initState();
    if (widget.locationId != null) _locationId.text = '${widget.locationId}';
    final existing = context.read<AppointmentFormCubit>().state.appointment;
    if (existing != null) _hydrateFrom(existing);
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _locationId.dispose();
    _interval.dispose();
    _type.dispose();
    _recurrence.dispose();
    super.dispose();
  }

  void _hydrateFrom(Appointment appt) {
    if (_hydrated) return;
    _hydrated = true;
    _title.text = appt.title;
    _notes.text = appt.notes ?? '';
    _type.value = appt.type;
    _startAt = appt.startAt;
    _endAt = appt.endAt;
    if (appt.locationId != null) _locationId.text = '${appt.locationId}';
    if (appt.recurrenceRule != null) {
      try {
        final rule = RecurrenceRule.parse(appt.recurrenceRule!);
        _recurrence.value = rule.freq;
        _interval.text = '${rule.interval}';
        _until = rule.until;
      } on FormatException {
        // leave recurrence empty
      }
    }
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _startAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _pickEnd() async {
    final initial = _endAt ?? _startAt.add(const Duration(minutes: 30));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _endAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _pickUntil() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _until,
      firstDate: _startAt,
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    setState(() => _until = date);
  }

  Future<void> _addOwner() async {
    final before = context.read<AppointmentFormCubit>().state.owners.map((o) => o.id).toSet();
    await context.push('/owners/new');
    if (!mounted) return;
    final cubit = context.read<AppointmentFormCubit>();
    await cubit.reloadOwnersAndPatients();
    final added = cubit.state.owners.where((o) => !before.contains(o.id)).toList();
    if (added.isNotEmpty) {
      await cubit.selectOwner(added.last.id);
    }
  }

  Future<void> _addPatient() async {
    final ownerId = context.read<AppointmentFormCubit>().state.selectedOwnerId;
    if (ownerId == null) return;
    final before = context.read<AppointmentFormCubit>().state.patients.map((p) => p.id).toSet();
    await context.push('/owners/$ownerId/patients/new');
    if (!mounted) return;
    final cubit = context.read<AppointmentFormCubit>();
    await cubit.reloadOwnersAndPatients();
    final added = cubit.state.patients.where((p) => !before.contains(p.id)).toList();
    if (added.isNotEmpty) {
      cubit.selectPatient(added.last.id);
    }
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppointmentFormCubit>().state;
    final ownerId = state.selectedOwnerId;
    final patientId = state.selectedPatientId;
    if (ownerId == null || patientId == null) return;

    final freq = _recurrence.value;
    String? rule;
    if (freq != null) {
      final interval = int.tryParse(_interval.text.trim()) ?? 1;
      rule = RecurrenceRule(freq: freq, interval: interval, until: _until).toJsonString();
    }
    final loc = int.tryParse(_locationId.text.trim());
    final ok = await context.read<AppointmentFormCubit>().save(
      SaveAppointmentParams(
        id: widget.appointmentId,
        patientId: patientId,
        ownerId: ownerId,
        startAt: _startAt,
        endAt: _endAt,
        title: _title.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        type: _type.value,
        recurrenceRule: rule,
        locationId: loc,
        overrideConflict: state.overrideConflict,
      ),
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? ArStrings.editAppointment : ArStrings.addAppointment)),
      body: BlocConsumer<AppointmentFormCubit, AppointmentFormState>(
        listenWhen: (p, c) => c.appointment != null && p.appointment != c.appointment,
        listener: (context, state) {
          final appt = state.appointment;
          if (appt != null) {
            _hydrateFrom(appt);
            setState(() {});
          }
        },
        builder: (context, state) {
          if (state.loadStatus.isLoading && state.appointment == null && !_hydrated) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.loadStatus.isFailed && state.appointment == null && _isEdit) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? ArStrings.errorGeneric),
                  const SizedBox(height: AppTheme.spacingM),
                  ElevatedButton(
                    onPressed: () => context.read<AppointmentFormCubit>().load(
                      appointmentId: widget.appointmentId,
                      initialOwnerId: widget.ownerId,
                      initialPatientId: widget.patientId,
                    ),
                    child: const Text(ArStrings.retry),
                  ),
                ],
              ),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: ArStrings.appointmentTitle),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? ArStrings.requiredField : null,
                ),
                const SizedBox(height: AppTheme.spacingM),
                SearchableEntityPicker<Owner>(
                  label: ArStrings.selectOwner,
                  items: state.owners,
                  labelOf: (o) => o.name,
                  idOf: (o) => o.id,
                  selectedId: state.selectedOwnerId,
                  onSelected: (o) => context.read<AppointmentFormCubit>().selectOwner(o.id),
                  onQueryChanged: (q) => context.read<AppointmentFormCubit>().searchOwners(q),
                  onAdd: _addOwner,
                  emptyHint: ArStrings.emptyOwners,
                ),
                if (_submitted && state.selectedOwnerId == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spacingS),
                    child: Text(
                      ArStrings.requiredField,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: AppTheme.spacingM),
                SearchableEntityPicker<Patient>(
                  label: ArStrings.selectPatient,
                  items: state.patients,
                  labelOf: (p) => p.name,
                  idOf: (p) => p.id,
                  selectedId: state.selectedPatientId,
                  enabled: state.selectedOwnerId != null,
                  onSelected: (p) => context.read<AppointmentFormCubit>().selectPatient(p.id),
                  onQueryChanged: (q) => context.read<AppointmentFormCubit>().searchPatients(q),
                  onAdd: state.selectedOwnerId != null ? _addPatient : null,
                  emptyHint: ArStrings.emptyPatients,
                ),
                if (_submitted && state.selectedOwnerId != null && state.selectedPatientId == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spacingS),
                    child: Text(
                      ArStrings.requiredField,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: AppTheme.spacingM),
                ValueListenableBuilder(
                  valueListenable: _type,
                  builder: (context, type, _) {
                    return DropdownButtonFormField<AppointmentType>(
                      key: ValueKey(type),
                      initialValue: type,
                      decoration: const InputDecoration(labelText: ArStrings.appointmentType),
                      items: AppointmentType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(AppointmentCard.typeLabel(t)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) _type.value = v;
                      },
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(ArStrings.startAt),
                  subtitle: Text(fmt.format(_startAt)),
                  trailing: const Icon(Icons.schedule),
                  onTap: _pickStart,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(ArStrings.endAt),
                  subtitle: Text(_endAt == null ? '—' : fmt.format(_endAt!)),
                  trailing: const Icon(Icons.schedule),
                  onTap: _pickEnd,
                ),
                ValueListenableBuilder(
                  valueListenable: _recurrence,
                  builder: (context, freq, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<RecurrenceFreq?>(
                          key: ValueKey(freq),
                          initialValue: freq,
                          decoration: const InputDecoration(labelText: ArStrings.recurrence),
                          items: const [
                            DropdownMenuItem(value: null, child: Text(ArStrings.noRecurrence)),
                            DropdownMenuItem(
                              value: RecurrenceFreq.weekly,
                              child: Text(ArStrings.everyWeek),
                            ),
                            DropdownMenuItem(
                              value: RecurrenceFreq.everyNDays,
                              child: Text(ArStrings.everyNDays),
                            ),
                          ],
                          onChanged: (v) => _recurrence.value = v,
                        ),
                        if (freq != null) ...[
                          const SizedBox(height: AppTheme.spacingM),
                          TextFormField(
                            controller: _interval,
                            decoration: const InputDecoration(
                              labelText: ArStrings.recurrenceInterval,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(ArStrings.recurrenceUntil),
                            subtitle: Text(DateFormat('yyyy-MM-dd').format(_until)),
                            onTap: _pickUntil,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _locationId,
                  decoration: const InputDecoration(labelText: ArStrings.locationIdLabel),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _notes,
                  decoration: const InputDecoration(labelText: ArStrings.notes),
                  maxLines: 3,
                ),
                if (state.hasConflict) ...[
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    ArStrings.conflictWarning,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  if (state.canOverride)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(ArStrings.overrideConflict),
                      value: state.overrideConflict,
                      onChanged: (v) =>
                          context.read<AppointmentFormCubit>().setOverrideConflict(v ?? false),
                    ),
                ],
                if (state.errorMessage != null && state.errorMessage != 'conflict') ...[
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
