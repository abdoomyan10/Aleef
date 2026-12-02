import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/get_appointment_durations_usecase.dart';
import '../../domain/usecases/save_setting_usecase.dart';

const _durationKeys = <AppointmentType, String>{
  AppointmentType.checkup: 'appointment_duration_checkup_min',
  AppointmentType.vaccine: 'appointment_duration_vaccine_min',
  AppointmentType.surgery: 'appointment_duration_surgery_min',
  AppointmentType.followUp: 'appointment_duration_follow_up_min',
  AppointmentType.emergency: 'appointment_duration_emergency_min',
};

class AppointmentDurationsState extends Equatable {
  const AppointmentDurationsState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.durations = const {},
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final Map<AppointmentType, int> durations;
  final String? errorMessage;

  AppointmentDurationsState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    Map<AppointmentType, int>? durations,
    String? errorMessage,
  }) {
    return AppointmentDurationsState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      durations: durations ?? this.durations,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [loadStatus, saveStatus, durations, errorMessage];
}

class AppointmentDurationsCubit extends Cubit<AppointmentDurationsState> {
  AppointmentDurationsCubit({
    required GetAppointmentDurationsUseCase getDurations,
    required SaveSettingUseCase saveSetting,
  }) : _getDurations = getDurations,
       _saveSetting = saveSetting,
       super(const AppointmentDurationsState());

  final GetAppointmentDurationsUseCase _getDurations;
  final SaveSettingUseCase _saveSetting;

  Future<void> load() async {
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final result = await _getDurations(const NoParams());
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (map) =>
          emit(state.copyWith(loadStatus: RequestStatus.success, durations: Map.of(map))),
    );
  }

  void updateLocal(AppointmentType type, int minutes) {
    emit(state.copyWith(durations: {...state.durations, type: minutes}));
  }

  Future<bool> saveAll() async {
    if (state.saveStatus.isLoading) return false;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    for (final entry in state.durations.entries) {
      final key = _durationKeys[entry.key];
      if (key == null) continue;
      final result = await _saveSetting(SaveSettingParams(key: key, value: '${entry.value}'));
      if (isClosed) return false;
      final failed = result.fold(
        onFailure: (f) {
          emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
          return true;
        },
        onSuccess: (_) => false,
      );
      if (failed) return false;
    }
    emit(state.copyWith(saveStatus: RequestStatus.success));
    return true;
  }
}
