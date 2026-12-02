import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../../visits/domain/usecases/list_patient_visits_usecase.dart';
import '../../../visits/domain/usecases/list_patient_weights_usecase.dart';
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
    this.errorMessage,
  });

  final RequestStatus status;
  final RequestStatus visitsStatus;
  final RequestStatus weightsStatus;
  final PatientDetails? details;
  final List<Visit> visits;
  final List<PatientWeight> weights;
  final String? errorMessage;

  PatientDetailState copyWith({
    RequestStatus? status,
    RequestStatus? visitsStatus,
    RequestStatus? weightsStatus,
    PatientDetails? details,
    List<Visit>? visits,
    List<PatientWeight>? weights,
    String? errorMessage,
  }) {
    return PatientDetailState(
      status: status ?? this.status,
      visitsStatus: visitsStatus ?? this.visitsStatus,
      weightsStatus: weightsStatus ?? this.weightsStatus,
      details: details ?? this.details,
      visits: visits ?? this.visits,
      weights: weights ?? this.weights,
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
    errorMessage,
  ];
}

class PatientDetailCubit extends Cubit<PatientDetailState> {
  PatientDetailCubit({
    required GetPatientUseCase getPatient,
    required ListPatientVisitsUseCase listVisits,
    required ListPatientWeightsUseCase listWeights,
  }) : _getPatient = getPatient,
       _listVisits = listVisits,
       _listWeights = listWeights,
       super(const PatientDetailState());

  final GetPatientUseCase _getPatient;
  final ListPatientVisitsUseCase _listVisits;
  final ListPatientWeightsUseCase _listWeights;

  Future<void> load(int id) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getPatient(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (d) => emit(state.copyWith(status: RequestStatus.success, details: d)),
    );
    await Future.wait([_loadVisits(id), _loadWeights(id)]);
  }

  Future<void> _loadVisits(int id) async {
    emit(state.copyWith(visitsStatus: RequestStatus.loading));
    final result = await _listVisits(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(visitsStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (visits) =>
          emit(state.copyWith(visitsStatus: RequestStatus.success, visits: visits)),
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
}
