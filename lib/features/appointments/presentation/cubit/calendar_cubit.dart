import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/list_appointments_usecase.dart';

enum CalendarViewMode { day, week, month }

class CalendarState extends Equatable {
  const CalendarState({
    this.status = RequestStatus.init,
    this.mode = CalendarViewMode.day,
    required this.focusedDay,
    this.appointments = const [],
    this.errorMessage,
  });

  final RequestStatus status;
  final CalendarViewMode mode;
  final DateTime focusedDay;
  final List<Appointment> appointments;
  final String? errorMessage;

  CalendarState copyWith({
    RequestStatus? status,
    CalendarViewMode? mode,
    DateTime? focusedDay,
    List<Appointment>? appointments,
    String? errorMessage,
  }) {
    return CalendarState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      focusedDay: focusedDay ?? this.focusedDay,
      appointments: appointments ?? this.appointments,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, mode, focusedDay, appointments, errorMessage];
}

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit(this._listAppointments) : super(CalendarState(focusedDay: DateTime.now()));

  final ListAppointmentsUseCase _listAppointments;

  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final range = _rangeFor(state.mode, state.focusedDay);
    final result = await _listAppointments(
      ListAppointmentsParams(rangeStart: range.$1, rangeEnd: range.$2),
    );
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (items) =>
          emit(state.copyWith(status: RequestStatus.success, appointments: items)),
    );
  }

  Future<void> setMode(CalendarViewMode mode) async {
    emit(state.copyWith(mode: mode));
    await load();
  }

  Future<void> setFocusedDay(DateTime day) async {
    emit(state.copyWith(focusedDay: DateTime(day.year, day.month, day.day)));
    await load();
  }

  Future<void> shift(int delta) async {
    final d = state.focusedDay;
    final next = switch (state.mode) {
      CalendarViewMode.day => d.add(Duration(days: delta)),
      CalendarViewMode.week => d.add(Duration(days: 7 * delta)),
      CalendarViewMode.month => DateTime(d.year, d.month + delta, d.day),
    };
    await setFocusedDay(next);
  }

  /// Returns inclusive start and exclusive end in local time.
  static (DateTime, DateTime) _rangeFor(CalendarViewMode mode, DateTime focused) {
    final day = DateTime(focused.year, focused.month, focused.day);
    return switch (mode) {
      CalendarViewMode.day => (day, day.add(const Duration(days: 1))),
      CalendarViewMode.week => () {
        final start = day.subtract(Duration(days: day.weekday % 7));
        return (start, start.add(const Duration(days: 7)));
      }(),
      CalendarViewMode.month => (DateTime(day.year, day.month), DateTime(day.year, day.month + 1)),
    };
  }
}
