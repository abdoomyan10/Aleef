import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/list_appointments_usecase.dart';
import '../../domain/usecases/mark_appointment_attended_usecase.dart';

class TodayAppointmentsState extends Equatable {
  const TodayAppointmentsState({
    this.status = RequestStatus.init,
    this.actionStatus = RequestStatus.init,
    this.appointments = const [],
    this.errorMessage,
    this.lastVisitId,
  });

  final RequestStatus status;
  final RequestStatus actionStatus;
  final List<Appointment> appointments;
  final String? errorMessage;
  final int? lastVisitId;

  TodayAppointmentsState copyWith({
    RequestStatus? status,
    RequestStatus? actionStatus,
    List<Appointment>? appointments,
    String? errorMessage,
    int? lastVisitId,
    bool clearLastVisitId = false,
  }) {
    return TodayAppointmentsState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      appointments: appointments ?? this.appointments,
      errorMessage: errorMessage,
      lastVisitId: clearLastVisitId ? null : (lastVisitId ?? this.lastVisitId),
    );
  }

  @override
  List<Object?> get props => [status, actionStatus, appointments, errorMessage, lastVisitId];
}

class TodayAppointmentsCubit extends Cubit<TodayAppointmentsState> {
  TodayAppointmentsCubit({
    required ListAppointmentsUseCase listAppointments,
    required CancelAppointmentUseCase cancelAppointment,
    required MarkAppointmentAttendedUseCase markAttended,
  }) : _listAppointments = listAppointments,
       _cancelAppointment = cancelAppointment,
       _markAttended = markAttended,
       super(const TodayAppointmentsState());

  final ListAppointmentsUseCase _listAppointments;
  final CancelAppointmentUseCase _cancelAppointment;
  final MarkAppointmentAttendedUseCase _markAttended;

  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.loading, clearLastVisitId: true));
    final result = await _listAppointments(const ListAppointmentsParams(today: true));
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (items) =>
          emit(state.copyWith(status: RequestStatus.success, appointments: items)),
    );
  }

  Future<void> cancel(int id) async {
    if (state.actionStatus.isLoading) return;
    emit(state.copyWith(actionStatus: RequestStatus.loading, clearLastVisitId: true));
    final result = await _cancelAppointment(CancelAppointmentParams(id));
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(actionStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (_) async {
        emit(state.copyWith(actionStatus: RequestStatus.success));
        await load();
      },
    );
  }

  Future<void> markAttended(int id) async {
    if (state.actionStatus.isLoading) return;
    emit(state.copyWith(actionStatus: RequestStatus.loading, clearLastVisitId: true));
    final result = await _markAttended(MarkAppointmentAttendedParams(id));
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(actionStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (r) async {
        emit(state.copyWith(actionStatus: RequestStatus.success, lastVisitId: r.visitId));
        await load();
      },
    );
  }
}
