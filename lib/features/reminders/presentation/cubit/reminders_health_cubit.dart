import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/utils/request_status.dart';

class RemindersHealthState extends Equatable {
  const RemindersHealthState({
    this.status = RequestStatus.init,
    this.permission = PermissionStatus.denied,
    this.exactAlarmAllowed = true,
    this.batteryOptimizationIgnored = false,
    this.pending = const [],
    this.lastScheduledAt,
    this.exactAlarmDeniedMessage = false,
    this.message,
  });

  final RequestStatus status;
  final PermissionStatus permission;
  final bool exactAlarmAllowed;
  final bool batteryOptimizationIgnored;
  final List<PendingScheduledItem> pending;
  final DateTime? lastScheduledAt;
  final bool exactAlarmDeniedMessage;
  final String? message;

  RemindersHealthState copyWith({
    RequestStatus? status,
    PermissionStatus? permission,
    bool? exactAlarmAllowed,
    bool? batteryOptimizationIgnored,
    List<PendingScheduledItem>? pending,
    DateTime? lastScheduledAt,
    bool? exactAlarmDeniedMessage,
    String? message,
  }) {
    return RemindersHealthState(
      status: status ?? this.status,
      permission: permission ?? this.permission,
      exactAlarmAllowed: exactAlarmAllowed ?? this.exactAlarmAllowed,
      batteryOptimizationIgnored: batteryOptimizationIgnored ?? this.batteryOptimizationIgnored,
      pending: pending ?? this.pending,
      lastScheduledAt: lastScheduledAt ?? this.lastScheduledAt,
      exactAlarmDeniedMessage: exactAlarmDeniedMessage ?? this.exactAlarmDeniedMessage,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    permission,
    exactAlarmAllowed,
    batteryOptimizationIgnored,
    pending,
    lastScheduledAt,
    exactAlarmDeniedMessage,
    message,
  ];
}

class RemindersHealthCubit extends Cubit<RemindersHealthState> {
  RemindersHealthCubit(this._scheduler) : super(const RemindersHealthState());

  final ReminderScheduler _scheduler;

  Future<void> refresh() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final snapshot = await _scheduler.permissionSnapshot();
    final pending = await _scheduler.pendingScheduled();
    if (isClosed) return;
    emit(
      state.copyWith(
        status: RequestStatus.success,
        permission: snapshot.notification,
        exactAlarmAllowed: snapshot.exactAlarmAllowed,
        batteryOptimizationIgnored: snapshot.batteryOptimizationIgnored,
        pending: pending,
        exactAlarmDeniedMessage: !snapshot.exactAlarmAllowed
            ? state.exactAlarmDeniedMessage
            : false,
      ),
    );
  }

  Future<void> requestPermission() async {
    await _scheduler.requestPermissions();
    await refresh();
  }

  Future<void> sendTest() async {
    await _scheduler.showTestNotification();
    if (isClosed) return;
    emit(state.copyWith(message: 'تم إرسال إشعار تجريبي'));
  }

  Future<void> rebuild() async {
    await _scheduler.rebuildAll();
    await refresh();
    if (isClosed) return;
    emit(state.copyWith(message: 'تمت إعادة الجدولة'));
  }

  Future<void> scheduleTest(Duration delay) async {
    emit(state.copyWith(status: RequestStatus.loading, exactAlarmDeniedMessage: false));
    final result = await _scheduler.scheduleTestReminder(delay);
    if (isClosed) return;

    if (result.exactAlarmDenied) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          exactAlarmDeniedMessage: true,
          message: 'يجب السماح بالمنبهات الدقيقة لجدولة التذكيرات',
        ),
      );
      return;
    }

    await refresh();
    if (isClosed) return;
    emit(
      state.copyWith(
        status: RequestStatus.success,
        lastScheduledAt: result.fireAt,
        exactAlarmDeniedMessage: false,
        message: 'تمت جدولة إشعار تجريبي',
      ),
    );
  }

  Future<void> openExactAlarmSettings() async {
    await _scheduler.openExactAlarmSettings();
    await refresh();
  }
}
