import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../../appointments/presentation/widgets/appointment_card.dart';
import '../../domain/usecases/get_appointment_durations_usecase.dart';
import '../../domain/usecases/save_setting_usecase.dart';
import '../cubit/appointment_durations_cubit.dart';

class AppointmentDurationsPage extends StatelessWidget {
  const AppointmentDurationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppointmentDurationsCubit(
        getDurations: getIt<GetAppointmentDurationsUseCase>(),
        saveSetting: getIt<SaveSettingUseCase>(),
      )..load(),
      child: const _AppointmentDurationsView(),
    );
  }
}

class _AppointmentDurationsView extends StatelessWidget {
  const _AppointmentDurationsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.appointmentDurations)),
      body: BlocConsumer<AppointmentDurationsCubit, AppointmentDurationsState>(
        listenWhen: (p, c) => p.saveStatus != c.saveStatus && c.saveStatus.isSuccess,
        listener: (context, state) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
        },
        builder: (context, state) {
          if (state.loadStatus.isLoading && state.durations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.loadStatus.isFailed && state.durations.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? ArStrings.errorGeneric),
                  const SizedBox(height: AppTheme.spacingM),
                  ElevatedButton(
                    onPressed: () => context.read<AppointmentDurationsCubit>().load(),
                    child: const Text(ArStrings.retry),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              for (final type in AppointmentType.values) ...[
                TextFormField(
                  key: ValueKey('${type.name}-${state.durations[type]}'),
                  initialValue: '${state.durations[type] ?? 30}',
                  decoration: InputDecoration(
                    labelText: '${AppointmentCard.typeLabel(type)} — ${ArStrings.durationMinutes}',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    final n = int.tryParse(v.trim());
                    if (n != null && n > 0) {
                      context.read<AppointmentDurationsCubit>().updateLocal(type, n);
                    }
                  },
                ),
                const SizedBox(height: AppTheme.spacingM),
              ],
              if (state.errorMessage != null)
                Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: AppTheme.spacingL),
              ElevatedButton(
                onPressed: state.saveStatus.isLoading
                    ? null
                    : () => context.read<AppointmentDurationsCubit>().saveAll(),
                child: state.saveStatus.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(ArStrings.save),
              ),
            ],
          );
        },
      ),
    );
  }
}
