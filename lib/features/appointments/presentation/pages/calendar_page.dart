import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/list_appointments_usecase.dart';
import '../cubit/calendar_cubit.dart';
import '../widgets/appointment_card.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CalendarCubit(getIt<ListAppointmentsUseCase>())..load(),
      child: const _CalendarView(),
    );
  }
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.calendar)),
      floatingActionButton: FloatingActionButton(
        tooltip: ArStrings.addAppointment,
        onPressed: () async {
          await context.push('/appointments/new');
          if (context.mounted) await context.read<CalendarCubit>().load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: BlocSelector<CalendarCubit, CalendarState, CalendarViewMode>(
              selector: (s) => s.mode,
              builder: (context, mode) {
                return SegmentedButton<CalendarViewMode>(
                  segments: const [
                    ButtonSegment(value: CalendarViewMode.day, label: Text(ArStrings.calendarDay)),
                    ButtonSegment(
                      value: CalendarViewMode.week,
                      label: Text(ArStrings.calendarWeek),
                    ),
                    ButtonSegment(
                      value: CalendarViewMode.month,
                      label: Text(ArStrings.calendarMonth),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => context.read<CalendarCubit>().setMode(s.first),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Row(
              children: [
                IconButton(
                  tooltip: ArStrings.cancel,
                  onPressed: () => context.read<CalendarCubit>().shift(-1),
                  icon: const Icon(Icons.chevron_right),
                ),
                Expanded(
                  child: BlocSelector<CalendarCubit, CalendarState, DateTime>(
                    selector: (s) => s.focusedDay,
                    builder: (context, day) {
                      return Text(
                        DateFormat('yyyy-MM-dd').format(day),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      );
                    },
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<CalendarCubit>().shift(1),
                  icon: const Icon(Icons.chevron_left),
                ),
              ],
            ),
          ),
          BlocBuilder<CalendarCubit, CalendarState>(
            buildWhen: (p, c) => p.mode != c.mode || p.focusedDay != c.focusedDay,
            builder: (context, state) {
              if (state.mode != CalendarViewMode.month) {
                return const SizedBox.shrink();
              }
              return _MonthGrid(
                focusedDay: state.focusedDay,
                onSelect: (d) => context.read<CalendarCubit>().setFocusedDay(d),
              );
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<CalendarCubit, CalendarState>(
              builder: (context, state) {
                if (state.status.isLoading && state.appointments.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status.isFailed && state.appointments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage ?? ArStrings.errorGeneric),
                        const SizedBox(height: AppTheme.spacingM),
                        ElevatedButton(
                          onPressed: () => context.read<CalendarCubit>().load(),
                          child: const Text(ArStrings.retry),
                        ),
                      ],
                    ),
                  );
                }
                if (state.appointments.isEmpty) {
                  return const Center(child: Text(ArStrings.emptyAppointments));
                }
                return ListView.separated(
                  itemCount: state.appointments.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final a = state.appointments[index];
                    return AppointmentCard(
                      appointment: a,
                      onTap: () async {
                        await context.push('/appointments/${a.id}/edit');
                        if (context.mounted) await context.read<CalendarCubit>().load();
                      },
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

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.focusedDay, required this.onSelect});

  final DateTime focusedDay;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(focusedDay.year, focusedDay.month);
    final daysInMonth = DateTime(focusedDay.year, focusedDay.month + 1, 0).day;
    final leading = first.weekday % 7;
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingS),
      child: Column(
        children: List.generate(rows, (row) {
          return Row(
            children: List.generate(7, (col) {
              final index = row * 7 + col;
              final dayNum = index - leading + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const Expanded(child: SizedBox(height: 40));
              }
              final date = DateTime(focusedDay.year, focusedDay.month, dayNum);
              final selected =
                  date.year == focusedDay.year &&
                  date.month == focusedDay.month &&
                  date.day == focusedDay.day;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(date),
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: selected
                        ? BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                          )
                        : null,
                    child: Text('$dayNum'),
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
