import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/list_appointments_usecase.dart';
import '../../domain/usecases/mark_appointment_attended_usecase.dart';
import '../cubit/today_appointments_cubit.dart';
import '../widgets/appointment_card.dart';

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
      )..load(),
      child: const _TodayAppointmentsView(),
    );
  }
}

class _TodayAppointmentsView extends StatelessWidget {
  const _TodayAppointmentsView();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: ArStrings.addAppointment,
        onPressed: () async {
          await context.push('/appointments/new');
          if (context.mounted) await context.read<TodayAppointmentsCubit>().load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          GradientHeader(
            title: ArStrings.today,
            actions: [
              IconButton(
                tooltip: ArStrings.openCalendar,
                onPressed: () => context.push('/calendar'),
                icon: const Icon(Icons.calendar_month_outlined),
              ),
            ],
          ),
          Expanded(
            child: BlocConsumer<TodayAppointmentsCubit, TodayAppointmentsState>(
              listenWhen: (p, c) => p.lastVisitId != c.lastVisitId && c.lastVisitId != null,
              listener: (context, state) {
                final visitId = state.lastVisitId;
                if (visitId != null) {
                  context.push('/visits/$visitId');
                }
              },
              builder: (context, state) {
                if (state.status.isLoading && state.appointments.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status.isFailed && state.appointments.isEmpty) {
                  return EmptyState(
                    title: state.errorMessage ?? ArStrings.errorGeneric,
                    icon: Icons.error_outline,
                    actionLabel: ArStrings.retry,
                    onAction: () => context.read<TodayAppointmentsCubit>().load(),
                  );
                }
                if (state.appointments.isEmpty) {
                  return EmptyState(
                    title: ArStrings.emptyAppointments,
                    icon: Icons.event_busy_outlined,
                    actionLabel: ArStrings.addAppointment,
                    onAction: () async {
                      await context.push('/appointments/new');
                      if (context.mounted) {
                        await context.read<TodayAppointmentsCubit>().load();
                      }
                    },
                  );
                }
                return ListView.separated(
                  itemCount: state.appointments.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: tokens.outline),
                  itemBuilder: (context, index) {
                    final a = state.appointments[index];
                    return AppointmentCard(
                      appointment: a,
                      onTap: () async {
                        await context.push('/appointments/${a.id}/edit');
                        if (context.mounted) {
                          await context.read<TodayAppointmentsCubit>().load();
                        }
                      },
                      onAttend: () => context.read<TodayAppointmentsCubit>().markAttended(a.id),
                      onCancel: () => context.read<TodayAppointmentsCubit>().cancel(a.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
