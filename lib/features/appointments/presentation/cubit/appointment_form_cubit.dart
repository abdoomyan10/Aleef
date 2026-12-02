import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/utils/request_status.dart';
import '../../../owners/domain/usecases/list_owners_usecase.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/check_appointment_conflict_usecase.dart';
import '../../domain/usecases/get_appointment_usecase.dart';
import '../../domain/usecases/save_appointment_usecase.dart';

class AppointmentFormState extends Equatable {
  const AppointmentFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.conflictStatus = RequestStatus.init,
    this.appointment,
    this.owners = const [],
    this.patients = const [],
    this.selectedOwnerId,
    this.selectedPatientId,
    this.hasConflict = false,
    this.canOverride = false,
    this.overrideConflict = false,
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final RequestStatus conflictStatus;
  final Appointment? appointment;
  final List<Owner> owners;
  final List<Patient> patients;
  final int? selectedOwnerId;
  final int? selectedPatientId;
  final bool hasConflict;
  final bool canOverride;
  final bool overrideConflict;
  final String? errorMessage;

  AppointmentFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    RequestStatus? conflictStatus,
    Appointment? appointment,
    List<Owner>? owners,
    List<Patient>? patients,
    int? selectedOwnerId,
    int? selectedPatientId,
    bool clearPatient = false,
    bool? hasConflict,
    bool? canOverride,
    bool? overrideConflict,
    String? errorMessage,
  }) {
    return AppointmentFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      conflictStatus: conflictStatus ?? this.conflictStatus,
      appointment: appointment ?? this.appointment,
      owners: owners ?? this.owners,
      patients: patients ?? this.patients,
      selectedOwnerId: selectedOwnerId ?? this.selectedOwnerId,
      selectedPatientId: clearPatient ? null : (selectedPatientId ?? this.selectedPatientId),
      hasConflict: hasConflict ?? this.hasConflict,
      canOverride: canOverride ?? this.canOverride,
      overrideConflict: overrideConflict ?? this.overrideConflict,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    saveStatus,
    conflictStatus,
    appointment,
    owners,
    patients,
    selectedOwnerId,
    selectedPatientId,
    hasConflict,
    canOverride,
    overrideConflict,
    errorMessage,
  ];
}

class AppointmentFormCubit extends Cubit<AppointmentFormState> {
  AppointmentFormCubit({
    required GetAppointmentUseCase getAppointment,
    required SaveAppointmentUseCase saveAppointment,
    required CheckAppointmentConflictUseCase checkConflict,
    required ListOwnersUseCase listOwners,
    required ListPatientsByOwnerUseCase listPatientsByOwner,
  }) : _getAppointment = getAppointment,
       _saveAppointment = saveAppointment,
       _checkConflict = checkConflict,
       _listOwners = listOwners,
       _listPatientsByOwner = listPatientsByOwner,
       super(const AppointmentFormState());

  final GetAppointmentUseCase _getAppointment;
  final SaveAppointmentUseCase _saveAppointment;
  final CheckAppointmentConflictUseCase _checkConflict;
  final ListOwnersUseCase _listOwners;
  final ListPatientsByOwnerUseCase _listPatientsByOwner;

  List<Patient> _patientsForOwner = const [];

  Future<void> load({int? appointmentId, int? initialOwnerId, int? initialPatientId}) async {
    emit(state.copyWith(loadStatus: RequestStatus.loading, errorMessage: null));
    final ownersResult = await _listOwners(const ListOwnersParams());
    if (isClosed) return;

    var owners = <Owner>[];
    final ownersFailed = ownersResult.fold(
      onFailure: (f) {
        emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message));
        return true;
      },
      onSuccess: (list) {
        owners = list;
        return false;
      },
    );
    if (ownersFailed) return;

    if (appointmentId != null) {
      final apptResult = await _getAppointment(appointmentId);
      if (isClosed) return;
      await apptResult.fold(
        onFailure: (f) async {
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message));
        },
        onSuccess: (appt) async {
          await _loadPatients(appt.ownerId);
          if (isClosed) return;
          emit(
            state.copyWith(
              loadStatus: RequestStatus.success,
              appointment: appt,
              owners: owners,
              selectedOwnerId: appt.ownerId,
              selectedPatientId: appt.patientId,
              patients: _patientsForOwner,
            ),
          );
        },
      );
      return;
    }

    emit(
      state.copyWith(
        loadStatus: RequestStatus.success,
        owners: owners,
        selectedOwnerId: initialOwnerId,
        selectedPatientId: initialPatientId,
      ),
    );
    if (initialOwnerId != null) {
      await selectOwner(initialOwnerId, keepPatientId: initialPatientId);
    }
  }

  Future<void> searchOwners(String query) async {
    final result = await _listOwners(ListOwnersParams(query: query));
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(errorMessage: f.message)),
      onSuccess: (owners) => emit(state.copyWith(owners: owners)),
    );
  }

  Future<void> selectOwner(int ownerId, {int? keepPatientId}) async {
    emit(state.copyWith(selectedOwnerId: ownerId, clearPatient: keepPatientId == null));
    await _loadPatients(ownerId);
    if (isClosed) return;
    emit(
      state.copyWith(
        patients: _filterPatients(''),
        selectedPatientId: keepPatientId,
        clearPatient: keepPatientId == null,
      ),
    );
  }

  Future<void> _loadPatients(int ownerId) async {
    final result = await _listPatientsByOwner(ownerId);
    if (isClosed) return;
    result.fold(
      onFailure: (f) {
        _patientsForOwner = const [];
        emit(state.copyWith(errorMessage: f.message, patients: const []));
      },
      onSuccess: (list) => _patientsForOwner = list,
    );
  }

  void searchPatients(String query) {
    emit(state.copyWith(patients: _filterPatients(query)));
  }

  List<Patient> _filterPatients(String query) {
    final q = query.trim();
    if (q.isEmpty) return List.of(_patientsForOwner);
    return _patientsForOwner.where((p) => p.name.contains(q)).toList();
  }

  void selectPatient(int patientId) {
    emit(state.copyWith(selectedPatientId: patientId));
  }

  Future<void> reloadOwnersAndPatients() async {
    final ownerId = state.selectedOwnerId;
    final patientId = state.selectedPatientId;
    await searchOwners('');
    if (ownerId != null) {
      await selectOwner(ownerId, keepPatientId: patientId);
    }
  }

  void setOverrideConflict(bool value) {
    emit(state.copyWith(overrideConflict: value));
  }

  Future<bool> save(SaveAppointmentParams params) async {
    if (state.saveStatus.isLoading) return false;

    final endAt = params.endAt ?? params.startAt.add(const Duration(minutes: 30));
    emit(state.copyWith(conflictStatus: RequestStatus.loading, errorMessage: null));
    final conflictResult = await _checkConflict(
      CheckAppointmentConflictParams(
        excludeId: params.id,
        startAt: params.startAt,
        endAt: endAt,
        type: params.type,
      ),
    );
    if (isClosed) return false;

    final override = params.overrideConflict || state.overrideConflict;
    final blocked = conflictResult.fold(
      onFailure: (f) {
        emit(
          state.copyWith(
            conflictStatus: RequestStatus.failed,
            saveStatus: RequestStatus.failed,
            errorMessage: f.message,
          ),
        );
        return true;
      },
      onSuccess: (c) {
        emit(
          state.copyWith(
            conflictStatus: RequestStatus.success,
            hasConflict: c.hasConflict,
            canOverride: c.canOverride,
          ),
        );
        if (c.hasConflict && !(override && c.canOverride)) {
          emit(
            state.copyWith(
              saveStatus: RequestStatus.failed,
              errorMessage: c.canOverride ? null : 'conflict',
            ),
          );
          return true;
        }
        return false;
      },
    );
    if (blocked) return false;

    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _saveAppointment(
      SaveAppointmentParams(
        id: params.id,
        patientId: params.patientId,
        ownerId: params.ownerId,
        startAt: params.startAt,
        endAt: endAt,
        title: params.title,
        notes: params.notes,
        type: params.type,
        status: params.status,
        recurrenceRule: params.recurrenceRule,
        locationId: params.locationId,
        overrideConflict: override || params.type == AppointmentType.emergency,
      ),
    );
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (_) {
        emit(state.copyWith(saveStatus: RequestStatus.success));
        return true;
      },
    );
  }
}
