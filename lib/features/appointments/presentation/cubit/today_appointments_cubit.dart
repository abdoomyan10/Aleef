import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/utils/request_status.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../inventory/domain/usecases/list_stock_overview_usecase.dart';
import '../../../owners/domain/usecases/get_owner_usecase.dart';
import '../../../patients/domain/usecases/get_patient_usecase.dart';
import '../../../settings/domain/usecases/get_setting_usecase.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/get_appointment_usecase.dart';
import '../../domain/usecases/list_appointments_usecase.dart';
import '../../domain/usecases/mark_appointment_attended_usecase.dart';
import '../../domain/usecases/save_appointment_usecase.dart';

class DayAppointmentVm extends Equatable {
  const DayAppointmentVm({
    required this.appointment,
    required this.patientName,
    required this.ownerName,
    this.speciesName,
    this.isEquine = false,
    this.hasLocation = false,
  });

  final Appointment appointment;
  final String patientName;
  final String ownerName;
  final String? speciesName;
  final bool isEquine;
  final bool hasLocation;

  @override
  List<Object?> get props => [
    appointment,
    patientName,
    ownerName,
    speciesName,
    isEquine,
    hasLocation,
  ];
}

class TodaySummary extends Equatable {
  const TodaySummary({this.total = 0, this.waiting = 0, this.done = 0, this.stockAlerts = 0});

  final int total;
  final int waiting;
  final int done;
  final int stockAlerts;

  @override
  List<Object?> get props => [total, waiting, done, stockAlerts];
}

class StockAlertVm extends Equatable {
  const StockAlertVm({required this.productId, required this.productName, required this.badge});

  final int productId;
  final String productName;
  final StockBadge badge;

  @override
  List<Object?> get props => [productId, productName, badge];
}

class TodayAppointmentsState extends Equatable {
  const TodayAppointmentsState({
    this.status = RequestStatus.init,
    this.actionStatus = RequestStatus.init,
    this.selectedDay,
    this.appointments = const [],
    this.dayItems = const [],
    this.weekAppointmentDays = const {},
    this.summary = const TodaySummary(),
    this.nextUp,
    this.alerts = const [],
    this.doctorName,
    this.reminderPermissionOk = true,
    this.errorMessage,
    this.lastVisitId,
  });

  final RequestStatus status;
  final RequestStatus actionStatus;
  final DateTime? selectedDay;
  final List<Appointment> appointments;
  final List<DayAppointmentVm> dayItems;
  final Set<DateTime> weekAppointmentDays;
  final TodaySummary summary;
  final DayAppointmentVm? nextUp;
  final List<StockAlertVm> alerts;
  final String? doctorName;
  final bool reminderPermissionOk;
  final String? errorMessage;
  final int? lastVisitId;

  TodayAppointmentsState copyWith({
    RequestStatus? status,
    RequestStatus? actionStatus,
    DateTime? selectedDay,
    List<Appointment>? appointments,
    List<DayAppointmentVm>? dayItems,
    Set<DateTime>? weekAppointmentDays,
    TodaySummary? summary,
    DayAppointmentVm? nextUp,
    bool clearNextUp = false,
    List<StockAlertVm>? alerts,
    String? doctorName,
    bool clearDoctorName = false,
    bool? reminderPermissionOk,
    String? errorMessage,
    int? lastVisitId,
    bool clearLastVisitId = false,
  }) {
    return TodayAppointmentsState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      selectedDay: selectedDay ?? this.selectedDay,
      appointments: appointments ?? this.appointments,
      dayItems: dayItems ?? this.dayItems,
      weekAppointmentDays: weekAppointmentDays ?? this.weekAppointmentDays,
      summary: summary ?? this.summary,
      nextUp: clearNextUp ? null : (nextUp ?? this.nextUp),
      alerts: alerts ?? this.alerts,
      doctorName: clearDoctorName ? null : (doctorName ?? this.doctorName),
      reminderPermissionOk: reminderPermissionOk ?? this.reminderPermissionOk,
      errorMessage: errorMessage,
      lastVisitId: clearLastVisitId ? null : (lastVisitId ?? this.lastVisitId),
    );
  }

  @override
  List<Object?> get props => [
    status,
    actionStatus,
    selectedDay,
    appointments,
    dayItems,
    weekAppointmentDays,
    summary,
    nextUp,
    alerts,
    doctorName,
    reminderPermissionOk,
    errorMessage,
    lastVisitId,
  ];
}

class TodayAppointmentsCubit extends Cubit<TodayAppointmentsState> {
  TodayAppointmentsCubit({
    required ListAppointmentsUseCase listAppointments,
    required CancelAppointmentUseCase cancelAppointment,
    required MarkAppointmentAttendedUseCase markAttended,
    required GetAppointmentUseCase getAppointment,
    required SaveAppointmentUseCase saveAppointment,
    required GetPatientUseCase getPatient,
    required GetOwnerUseCase getOwner,
    required GetSettingUseCase getSetting,
    required ListStockOverviewUseCase listStockOverview,
    required ReminderScheduler reminderScheduler,
    DateTime Function()? now,
  }) : _listAppointments = listAppointments,
       _cancelAppointment = cancelAppointment,
       _markAttended = markAttended,
       _getAppointment = getAppointment,
       _saveAppointment = saveAppointment,
       _getPatient = getPatient,
       _getOwner = getOwner,
       _getSetting = getSetting,
       _listStockOverview = listStockOverview,
       _reminderScheduler = reminderScheduler,
       _now = now ?? DateTime.now,
       super(const TodayAppointmentsState());

  final ListAppointmentsUseCase _listAppointments;
  final CancelAppointmentUseCase _cancelAppointment;
  final MarkAppointmentAttendedUseCase _markAttended;
  final GetAppointmentUseCase _getAppointment;
  final SaveAppointmentUseCase _saveAppointment;
  final GetPatientUseCase _getPatient;
  final GetOwnerUseCase _getOwner;
  final GetSettingUseCase _getSetting;
  final ListStockOverviewUseCase _listStockOverview;
  final ReminderScheduler _reminderScheduler;
  final DateTime Function() _now;

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime weekStart(DateTime day) {
    final d = dateOnly(day);
    return d.subtract(Duration(days: d.weekday % 7));
  }

  Future<void> load() async {
    if (isClosed) return;
    final day = state.selectedDay ?? dateOnly(_now());
    emit(state.copyWith(status: RequestStatus.loading, selectedDay: day, clearLastVisitId: true));
    await _refreshAll(day);
  }

  Future<void> refresh() => load();

  Future<void> selectDay(DateTime day) async {
    if (isClosed) return;
    final selected = dateOnly(day);
    final previousWeek = state.selectedDay == null ? null : weekStart(state.selectedDay!);
    emit(
      state.copyWith(
        selectedDay: selected,
        status: RequestStatus.loading,
        clearLastVisitId: true,
        clearNextUp: true,
      ),
    );
    final sameWeek = previousWeek != null && previousWeek == weekStart(selected);
    await _refreshDay(selected, reloadWeek: !sameWeek);
  }

  Future<void> jumpToToday() => selectDay(dateOnly(_now()));

  Future<void> cancel(int id) async {
    if (state.actionStatus.isLoading) return;
    emit(state.copyWith(actionStatus: RequestStatus.loading, clearLastVisitId: true));
    final result = await _cancelAppointment(CancelAppointmentParams(id));
    if (isClosed) return;
    await result.fold(
      onFailure: (f) async =>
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
    await result.fold(
      onFailure: (f) async =>
          emit(state.copyWith(actionStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (r) async {
        emit(state.copyWith(actionStatus: RequestStatus.success, lastVisitId: r.visitId));
        await load();
      },
    );
  }

  Future<void> markNoShow(int id) async {
    if (state.actionStatus.isLoading) return;
    emit(state.copyWith(actionStatus: RequestStatus.loading, clearLastVisitId: true));
    final existing = await _getAppointment(id);
    if (isClosed) return;
    final appointment = existing.fold(
      onFailure: (f) {
        emit(state.copyWith(actionStatus: RequestStatus.failed, errorMessage: f.message));
        return null;
      },
      onSuccess: (a) => a,
    );
    if (appointment == null) return;

    final result = await _saveAppointment(
      SaveAppointmentParams(
        id: appointment.id,
        patientId: appointment.patientId,
        ownerId: appointment.ownerId,
        startAt: appointment.startAt,
        endAt: appointment.endAt,
        title: appointment.title,
        notes: appointment.notes,
        type: appointment.type,
        status: AppointmentStatus.noShow,
        recurrenceRule: appointment.recurrenceRule,
        locationId: appointment.locationId,
      ),
    );
    if (isClosed) return;
    await result.fold(
      onFailure: (f) async =>
          emit(state.copyWith(actionStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (_) async {
        emit(state.copyWith(actionStatus: RequestStatus.success));
        await load();
      },
    );
  }

  Future<void> _refreshAll(DateTime day) async {
    final meta = await Future.wait<Object?>([
      _fetchDoctorName(),
      _fetchReminderOk(),
      _fetchStockAlerts(),
    ]);
    if (isClosed) return;
    final doctorName = meta[0] as String?;
    final reminderOk = meta[1]! as bool;
    final alerts = meta[2]! as List<StockAlertVm>;
    emit(
      state.copyWith(
        doctorName: doctorName,
        clearDoctorName: doctorName == null,
        reminderPermissionOk: reminderOk,
        alerts: alerts,
      ),
    );
    await _refreshDay(day, reloadWeek: true);
  }

  Future<void> _refreshDay(DateTime day, {required bool reloadWeek}) async {
    final dayResult = await _listAppointments(
      ListAppointmentsParams(rangeStart: day, rangeEnd: day.add(const Duration(days: 1))),
    );
    if (isClosed) return;

    await dayResult.fold(
      onFailure: (f) async {
        emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message));
      },
      onSuccess: (items) async {
        final sorted = [...items]..sort((a, b) => a.startAt.compareTo(b.startAt));
        final vms = await _enrich(sorted);
        if (isClosed) return;

        var weekDays = state.weekAppointmentDays;
        if (reloadWeek) {
          weekDays = await _loadWeekDots(day);
          if (isClosed) return;
        }

        final waiting = sorted.where((a) => a.status == AppointmentStatus.scheduled).length;
        final done = sorted
            .where(
              (a) =>
                  a.status == AppointmentStatus.attended || a.status == AppointmentStatus.completed,
            )
            .length;
        final next = _findNextUp(vms);

        emit(
          state.copyWith(
            status: RequestStatus.success,
            selectedDay: day,
            appointments: sorted,
            dayItems: vms,
            weekAppointmentDays: weekDays,
            summary: TodaySummary(
              total: sorted.length,
              waiting: waiting,
              done: done,
              stockAlerts: state.alerts.length,
            ),
            nextUp: next,
            clearNextUp: next == null,
            errorMessage: null,
          ),
        );
      },
    );
  }

  Future<Set<DateTime>> _loadWeekDots(DateTime day) async {
    final start = weekStart(day);
    final end = start.add(const Duration(days: 7));
    final result = await _listAppointments(
      ListAppointmentsParams(rangeStart: start, rangeEnd: end),
    );
    return result.fold(
      onFailure: (_) => state.weekAppointmentDays,
      onSuccess: (items) => {for (final a in items) dateOnly(a.startAt.toLocal())},
    );
  }

  Future<String?> _fetchDoctorName() async {
    final setting = await _getSetting(const GetSettingParams('doctor_name'));
    final name = setting.fold(onFailure: (_) => null, onSuccess: (v) => v);
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<bool> _fetchReminderOk() async {
    final snapshot = await _reminderScheduler.permissionSnapshot();
    return snapshot.notification.isGranted && snapshot.exactAlarmAllowed;
  }

  Future<List<StockAlertVm>> _fetchStockAlerts() async {
    final result = await _listStockOverview(const ListStockOverviewParams());
    return result.fold(
      onFailure: (_) => const <StockAlertVm>[],
      onSuccess: (overview) {
        const severity = [
          StockBadge.expired,
          StockBadge.expiring7,
          StockBadge.expiring30,
          StockBadge.expiring60,
          StockBadge.low,
        ];
        final alerts = <StockAlertVm>[];
        for (final p in overview) {
          StockBadge? badge;
          for (final s in severity) {
            if (p.badges.contains(s)) {
              badge = s;
              break;
            }
          }
          if (badge == null) continue;
          alerts.add(
            StockAlertVm(productId: p.product.id, productName: p.product.nameAr, badge: badge),
          );
        }
        return alerts;
      },
    );
  }

  Future<List<DayAppointmentVm>> _enrich(List<Appointment> items) async {
    final patientCache = <int, ({String name, String? species, bool equine})>{};
    final ownerCache = <int, String>{};
    final out = <DayAppointmentVm>[];

    for (final a in items) {
      var patientName = '#${a.patientId}';
      String? speciesName;
      var isEquine = false;
      if (!patientCache.containsKey(a.patientId)) {
        final pr = await _getPatient(a.patientId);
        pr.fold(
          onFailure: (_) {},
          onSuccess: (d) {
            patientCache[a.patientId] = (
              name: d.patient.name,
              species: d.species.nameAr,
              equine: d.species.isEquine,
            );
          },
        );
      }
      final p = patientCache[a.patientId];
      if (p != null) {
        patientName = p.name;
        speciesName = p.species;
        isEquine = p.equine;
      }

      var ownerName = '#${a.ownerId}';
      if (!ownerCache.containsKey(a.ownerId)) {
        final or = await _getOwner(a.ownerId);
        or.fold(onFailure: (_) {}, onSuccess: (o) => ownerCache[a.ownerId] = o.name);
      }
      ownerName = ownerCache[a.ownerId] ?? ownerName;

      out.add(
        DayAppointmentVm(
          appointment: a,
          patientName: patientName,
          ownerName: ownerName,
          speciesName: speciesName,
          isEquine: isEquine,
          hasLocation: a.locationId != null,
        ),
      );
    }
    return out;
  }

  DayAppointmentVm? _findNextUp(List<DayAppointmentVm> items) {
    final now = _now();
    for (final vm in items) {
      final a = vm.appointment;
      if (a.status != AppointmentStatus.scheduled) continue;
      final end = a.endAt ?? a.startAt;
      if (!end.isBefore(now)) return vm;
    }
    return null;
  }
}
