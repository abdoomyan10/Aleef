import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/patients_repository.dart';
import '../../domain/usecases/get_patient_usecase.dart';

class PatientDetailState extends Equatable {
  const PatientDetailState({this.status = RequestStatus.init, this.details, this.errorMessage});

  final RequestStatus status;
  final PatientDetails? details;
  final String? errorMessage;

  PatientDetailState copyWith({
    RequestStatus? status,
    PatientDetails? details,
    String? errorMessage,
  }) {
    return PatientDetailState(
      status: status ?? this.status,
      details: details ?? this.details,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, details, errorMessage];
}

class PatientDetailCubit extends Cubit<PatientDetailState> {
  PatientDetailCubit(this._getPatient) : super(const PatientDetailState());

  final GetPatientUseCase _getPatient;

  Future<void> load(int id) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getPatient(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (d) => emit(state.copyWith(status: RequestStatus.success, details: d)),
    );
  }
}
