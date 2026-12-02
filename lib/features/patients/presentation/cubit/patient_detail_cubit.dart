import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/utils/request_status.dart';
import '../../../appointments/domain/repositories/appointments_repository.dart';
import '../../../appointments/domain/usecases/list_appointments_usecase.dart';
import '../../../visits/domain/repositories/visits_repository.dart';
import '../../../visits/domain/usecases/get_visit_usecase.dart';
import '../../../visits/domain/usecases/list_patient_visits_usecase.dart';
import '../../../visits/domain/usecases/list_patient_weights_usecase.dart';
import '../../domain/patient_age.dart';
import '../../domain/repositories/patients_repository.dart';
import '../../domain/usecases/get_patient_usecase.dart';

class PatientDetailState extends Equatable {
  const PatientDetailState({
    this.status = RequestStatus.init,
    this.visitsStatus = RequestStatus.init,
    this.weightsStatus = RequestStatus.init,
    this.details,
    this.visits = const [],
    this.weights = const [],
    this.nextAppointment,
    this.expandedVisitId,
    this.expandedVisitDetails,
    this.errorMessage,
  });

  final RequestStatus status;
  final RequestStatus visitsStatus;
  final RequestStatus weightsStatus;
  final PatientDetails? details;
  final List<Visit> visits;
  final List<PatientWeight> weights;
  final Appointment? nextAppointment;
  final int? expandedVisitId;
  final VisitDetails? expandedVisitDetails;
  final String? errorMessage;

  String? get ageLabel {
    final b = details?.patient.birthDate;
    if (b == null) return null;
    return PatientAge.formatAge(b);
  }

  PatientWeight? get lastWeight => weights.isEmpty ? null : weights.last;

  Visit? get lastVisit => visits.isEmpty ? null : visits.first;

  PatientDetailState copyWith({
    RequestStatus? status,
    RequestStatus? visitsStatus,
    RequestStatus? weightsStatus,
    PatientDetails? details,
    List<Visit>? visits,
    List<PatientWeight>? weights,
    Appointment? nextAppointment,
    bool clearNextAppointment = false,
    int? expandedVisitId,
    bool clearExpanded = false,
    VisitDetails? expandedVisitDetails,
    String? errorMessage,
  }) {
    return PatientDetailState(
      status: status ?? this.status,
      visitsStatus: visitsStatus ?? this.visitsStatus,
      weightsStatus: weightsStatus ?? this.weightsStatus,
      details: details ?? this.details,
      visits: visits ?? this.visits,
      weights: weights ?? this.weights,
      nextAppointment: clearNextAppointment ? null : (nextAppointment ?? this.nextAppointment),
      expandedVisitId: clearExpanded ? null : (expandedVisitId ?? this.expandedVisitId),
      expandedVisitDetails: clearExpanded
          ? null
          : (expandedVisitDetails ?? this.expandedVisitDetails),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    visitsStatus,
    weightsStatus,
    details,
    visits,
    weights,
    nextAppointment,
    expandedVisitId,
    expandedVisitDetails,
    errorMessage,
  ];
}

class PatientDetailCubit extends Cubit<PatientDetailState> {
  PatientDetailCubit({
    required GetPatientUseCase getPatient,
    required ListPatientVisitsUseCase listVisits,
    required ListPatientWeightsUseCase listWeights,
    required ListAppointmentsUseCase listAppointments,
    required GetVisitUseCase getVisit,
    DateTime Function()? now,
  }) : _getPatient = getPatient,
       _listVisits = listVisits,
       _listWeights = listWeights,
       _listAppointments = listAppointments,
       _getVisit = getVisit,
       _now = now ?? DateTime.now,
       super(const PatientDetailState());

  final GetPatientUseCase _getPatient;
  final ListPatientVisitsUseCase _listVisits;
  final ListPatientWeightsUseCase _listWeights;
  final ListAppointmentsUseCase _listAppointments;
  final GetVisitUseCase _getVisit;
  final DateTime Function() _now;

  Future<void> load(int id) async {
    emit(state.copyWith(status: RequestStatus.loading, clearExpanded: true));
    final result = await _getPatient(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (d) => emit(state.copyWith(status: RequestStatus.success, details: d)),
    );
    await Future.wait([_loadVisits(id), _loadWeights(id), _loadNextAppointment(id)]);
  }

  Future<void> toggleVisitExpanded(int visitId) async {
    if (state.expandedVisitId == visitId) {
      emit(state.copyWith(clearExpanded: true));
      return;
    }
    emit(state.copyWith(expandedVisitId: visitId, expandedVisitDetails: null));
    final result = await _getVisit(visitId);
    if (isClosed) return;
    result.fold(
      onFailure: (_) {},
      onSuccess: (details) {
        if (state.expandedVisitId == visitId) {
          emit(state.copyWith(expandedVisitDetails: details));
        }
      },
    );
  }

  Future<void> _loadVisits(int id) async {
    emit(state.copyWith(visitsStatus: RequestStatus.loading));
    final result = await _listVisits(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(visitsStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (visits) {
        final sorted = [...visits]..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
        emit(state.copyWith(visitsStatus: RequestStatus.success, visits: sorted));
      },
    );
  }

  Future<void> _loadWeights(int id) async {
    emit(state.copyWith(weightsStatus: RequestStatus.loading));
    final result = await _listWeights(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(weightsStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (weights) {
        final sorted = [...weights]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
        emit(state.copyWith(weightsStatus: RequestStatus.success, weights: sorted));
      },
    );
  }

  Future<void> _loadNextAppointment(int patientId) async {
    final now = _now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 90));
    final result = await _listAppointments(
      ListAppointmentsParams(rangeStart: start, rangeEnd: end),
    );
    if (isClosed) return;
    result.fold(
      onFailure: (_) => emit(state.copyWith(clearNextAppointment: true)),
      onSuccess: (items) {
        final upcoming =
            items
                .where(
                  (a) =>
                      a.patientId == patientId &&
                      a.status == AppointmentStatus.scheduled &&
                      !a.startAt.isBefore(now),
                )
                .toList()
              ..sort((a, b) => a.startAt.compareTo(b.startAt));
        if (upcoming.isEmpty) {
          emit(state.copyWith(clearNextAppointment: true));
        } else {
          emit(state.copyWith(nextAppointment: upcoming.first));
        }
      },
    );
  }
}
