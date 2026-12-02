import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../inventory/domain/usecases/list_stock_overview_usecase.dart';
import '../../../owners/domain/usecases/get_owner_usecase.dart';
import '../../../patients/domain/usecases/get_patient_usecase.dart';
import '../../../settings/domain/usecases/get_setting_usecase.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/get_appointment_usecase.dart';
import '../../domain/usecases/list_appointments_usecase.dart';
import '../../domain/usecases/mark_appointment_attended_usecase.dart';
import '../../domain/usecases/save_appointment_usecase.dart';
import '../cubit/today_appointments_cubit.dart';
import '../widgets/appointment_timeline.dart';
import '../widgets/next_appointment_card.dart';
import '../widgets/today_alerts_row.dart';
import '../widgets/today_summary_row.dart';
import '../widgets/week_day_strip.dart';

class TodayAppointmentsPage extends StatelessWidget {
  const TodayAppointmentsPage({super.key, this.cubit});

  /// When set (tests), skips creating a new cubit and does not call [load].
  final TodayAppointmentsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(value: existing, child: const _TodayAppointmentsView());
    }
    return BlocProvider(
      create: (_) => TodayAppointmentsCubit(
        listAppointments: getIt<ListAppointmentsUseCase>(),
        cancelAppointment: getIt<CancelAppointmentUseCase>(),
        markAttended: getIt<MarkAppointmentAttendedUseCase>(),
        getAppointment: getIt<GetAppointmentUseCase>(),
        saveAppointment: getIt<SaveAppointmentUseCase>(),
        getPatient: getIt<GetPatientUseCase>(),
        getOwner: getIt<GetOwnerUseCase>(),
        getSetting: getIt<GetSettingUseCase>(),
        listStockOverview: getIt<ListStockOverviewUseCase>(),
        reminderScheduler: getIt<ReminderScheduler>(),
      )..load(),
      child: const _TodayAppointmentsView(),
    );
  }
}

class _TodayAppointmentsView extends StatefulWidget {
  const _TodayAppointmentsView();

  @override
  State<_TodayAppointmentsView> createState() => _TodayAppointmentsViewState();
}

class _TodayAppointmentsViewState extends State<_TodayAppointmentsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stagger;
  var _didStagger = false;

  @override
  void initState() {
    super.initState();
    _stagger = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  }

  @override
  void dispose() {
    _stagger.dispose();
    super.dispose();
  }

  void _maybeStagger(RequestStatus status) {
    if (_didStagger || !status.isSuccess) return;
    _didStagger = true;
    if (TickerMode.valuesOf(context).enabled && !MediaQuery.disableAnimationsOf(context)) {
      _stagger.forward(from: 0);
    } else {
      _stagger.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      body: BlocConsumer<TodayAppointmentsCubit, TodayAppointmentsState>(
        listenWhen: (p, c) =>
            (p.lastVisitId != c.lastVisitId && c.lastVisitId != null) || p.status != c.status,
        listener: (context, state) {
          _maybeStagger(state.status);
          final visitId = state.lastVisitId;
          if (visitId != null) {
            context.push('/visits/$visitId');
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              GradientHeader(
                title: ArStrings.today,
                titleWidget: _GreetingTitle(
                  doctorName: state.doctorName,
                  onGradient: tokens.onPrimary,
                ),
                actions: [
                  IconButton(
                    tooltip: ArStrings.remindersHealth,
                    onPressed: () => context.push('/reminders/health'),
                    icon: Badge(
                      isLabelVisible: !state.reminderPermissionOk,
                      smallSize: 8,
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                  IconButton(
                    tooltip: ArStrings.openCalendar,
                    onPressed: () => context.push('/calendar'),
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                ],
              ),
              Expanded(
                child: _TodayBody(state: state, stagger: _stagger),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({required this.state, required this.stagger});

  final TodayAppointmentsState state;
  final AnimationController stagger;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (state.status.isLoading && state.dayItems.isEmpty && state.appointments.isEmpty) {
      return _TodaySkeleton(tokens: tokens);
    }
    if (state.status.isFailed && state.dayItems.isEmpty) {
      return EmptyState(
        title: state.errorMessage ?? ArStrings.errorGeneric,
        icon: Icons.error_outline,
        actionLabel: ArStrings.retry,
        onAction: () => context.read<TodayAppointmentsCubit>().load(),
      );
    }

    final selected = state.selectedDay ?? TodayAppointmentsCubit.dateOnly(DateTime.now());

    return RefreshIndicator(
      onRefresh: () => context.read<TodayAppointmentsCubit>().refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
          SliverToBoxAdapter(
            child: _Staggered(
              controller: stagger,
              index: 0,
              child: WeekDayStrip(
                selectedDay: selected,
                appointmentDays: state.weekAppointmentDays,
                onSelectDay: (d) => context.read<TodayAppointmentsCubit>().selectDay(d),
                onJumpToToday: () => context.read<TodayAppointmentsCubit>().jumpToToday(),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
          SliverToBoxAdapter(
            child: _Staggered(
              controller: stagger,
              index: 1,
              child: TodaySummaryRow(summary: state.summary),
            ),
          ),
          if (state.nextUp != null) ...[
            SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
            SliverToBoxAdapter(
              child: _Staggered(
                controller: stagger,
                index: 2,
                child: NextAppointmentCard(
                  item: state.nextUp!,
                  onAttend: () => context.read<TodayAppointmentsCubit>().markAttended(
                    state.nextUp!.appointment.id,
                  ),
                ),
              ),
            ),
          ],
          if (state.alerts.isNotEmpty) ...[
            SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
            SliverToBoxAdapter(
              child: _Staggered(
                controller: stagger,
                index: 3,
                child: TodayAlertsRow(alerts: state.alerts, onTap: (_) => context.go('/inventory')),
              ),
            ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: tokens.spacingXL)),
          if (state.dayItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                title: ArStrings.emptyAppointmentsFriendly,
                icon: Icons.event_busy_outlined,
                actionLabel: ArStrings.addAppointment,
                onAction: () async {
                  await context.push('/appointments/new');
                  if (context.mounted) {
                    await context.read<TodayAppointmentsCubit>().load();
                  }
                },
              ),
            )
          else
            SliverToBoxAdapter(
              child: _Staggered(
                controller: stagger,
                index: 4,
                child: AppointmentTimeline(
                  items: state.dayItems,
                  now: DateTime.now(),
                  onTap: (item) async {
                    await context.push('/appointments/${item.appointment.id}/edit');
                    if (context.mounted) {
                      await context.read<TodayAppointmentsCubit>().load();
                    }
                  },
                  onAttend: (item) =>
                      context.read<TodayAppointmentsCubit>().markAttended(item.appointment.id),
                  onCancel: (item) =>
                      context.read<TodayAppointmentsCubit>().cancel(item.appointment.id),
                  onNoShow: (item) =>
                      context.read<TodayAppointmentsCubit>().markNoShow(item.appointment.id),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 88.h)),
        ],
      ),
    );
  }
}

class _Staggered extends StatelessWidget {
  const _Staggered({required this.controller, required this.index, required this.child});

  final AnimationController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.12).clamp(0.0, 0.7);
    final end = (start + 0.35).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}

class _GreetingTitle extends StatelessWidget {
  const _GreetingTitle({required this.doctorName, required this.onGradient});

  final String? doctorName;
  final Color onGradient;

  @override
  Widget build(BuildContext context) {
    final greeting = doctorName == null || doctorName!.isEmpty
        ? ArStrings.greetingGeneric
        : '${ArStrings.greetingDoctorPrefix}$doctorName';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: onGradient),
        ),
        Text(
          ArStrings.today,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: onGradient.withValues(alpha: 0.9)),
        ),
      ],
    );
  }
}

class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton({required this.tokens});

  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(tokens.spacingL),
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) SizedBox(width: tokens.spacingXS),
              Expanded(
                child: SkeletonBox(height: 64.h, borderRadius: tokens.radiusField),
              ),
            ],
          ],
        ),
        SizedBox(height: tokens.spacingL),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: tokens.spacingS),
              Expanded(
                child: SkeletonBox(height: 88.h, borderRadius: tokens.radiusCard),
              ),
            ],
          ],
        ),
        SizedBox(height: tokens.spacingL),
        SkeletonBox(height: 120.h, borderRadius: tokens.radiusCard),
        SizedBox(height: tokens.spacingL),
        for (var i = 0; i < 3; i++) ...[
          SkeletonBox(height: 72.h, borderRadius: tokens.radiusCard),
          SizedBox(height: tokens.spacingM),
        ],
      ],
    );
  }
}
