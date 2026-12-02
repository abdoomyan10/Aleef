import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../domain/usecases/get_owner_usecase.dart';

class OwnerDetailState extends Equatable {
  const OwnerDetailState({
    this.status = RequestStatus.init,
    this.owner,
    this.patients = const [],
    this.errorMessage,
  });

  final RequestStatus status;
  final Owner? owner;
  final List<Patient> patients;
  final String? errorMessage;

  OwnerDetailState copyWith({
    RequestStatus? status,
    Owner? owner,
    List<Patient>? patients,
    String? errorMessage,
  }) {
    return OwnerDetailState(
      status: status ?? this.status,
      owner: owner ?? this.owner,
      patients: patients ?? this.patients,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, owner, patients, errorMessage];
}

class OwnerDetailCubit extends Cubit<OwnerDetailState> {
  OwnerDetailCubit({
    required GetOwnerUseCase getOwner,
    required ListPatientsByOwnerUseCase listPatients,
  }) : _getOwner = getOwner,
       _listPatients = listPatients,
       super(const OwnerDetailState());

  final GetOwnerUseCase _getOwner;
  final ListPatientsByOwnerUseCase _listPatients;

  Future<void> load(int ownerId) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final ownerResult = await _getOwner(ownerId);
    if (isClosed) return;
    final owner = ownerResult.valueOrNull;
    if (owner == null) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          errorMessage: ownerResult.failureOrNull?.message,
        ),
      );
      return;
    }
    final patientsResult = await _listPatients(ownerId);
    if (isClosed) return;
    patientsResult.fold(
      onFailure: (f) =>
          emit(state.copyWith(status: RequestStatus.failed, owner: owner, errorMessage: f.message)),
      onSuccess: (patients) =>
          emit(state.copyWith(status: RequestStatus.success, owner: owner, patients: patients)),
    );
  }
}
