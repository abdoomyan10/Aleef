import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../../visits/domain/usecases/list_patient_visits_usecase.dart';
import '../../../visits/domain/usecases/list_patient_weights_usecase.dart';
import '../../../visits/presentation/widgets/visit_timeline.dart';
import '../../../visits/presentation/widgets/weight_chart.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../cubit/patient_detail_cubit.dart';

class PatientDetailPage extends StatelessWidget {
  const PatientDetailPage({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientDetailCubit(
        getPatient: getIt<GetPatientUseCase>(),
        listVisits: getIt<ListPatientVisitsUseCase>(),
        listWeights: getIt<ListPatientWeightsUseCase>(),
      )..load(patientId),
      child: _PatientDetailView(patientId: patientId),
    );
  }
}

class _PatientDetailView extends StatelessWidget {
  const _PatientDetailView({required this.patientId});
  final int patientId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(ArStrings.patientDetails),
        actions: [
          BlocBuilder<PatientDetailCubit, PatientDetailState>(
            builder: (context, state) {
              final ownerId = state.details?.patient.ownerId;
              return IconButton(
                tooltip: ArStrings.editPatient,
                onPressed: ownerId == null
                    ? null
                    : () async {
                        await context.push('/owners/$ownerId/patients/$patientId/edit');
                        if (context.mounted) {
                          await context.read<PatientDetailCubit>().load(patientId);
                        }
                      },
                icon: const Icon(Icons.edit),
              );
            },
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<PatientDetailCubit, PatientDetailState>(
        buildWhen: (p, c) => p.details != c.details,
        builder: (context, state) {
          final d = state.details;
          if (d == null) return const SizedBox.shrink();
          return FloatingActionButton(
            tooltip: ArStrings.addVisit,
            onPressed: () async {
              await context.push(
                '/patients/$patientId/visits/new'
                '?ownerId=${d.patient.ownerId}&equine=${d.species.isEquine}',
              );
              if (context.mounted) {
                await context.read<PatientDetailCubit>().load(patientId);
              }
            },
            child: const Icon(Icons.add),
          );
        },
      ),
      body: BlocBuilder<PatientDetailCubit, PatientDetailState>(
        builder: (context, state) {
          if (state.status.isLoading && state.details == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status.isFailed || state.details == null) {
            return Center(child: Text(state.errorMessage ?? ArStrings.errorGeneric));
          }
          final d = state.details!;
          final p = d.patient;
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              Text(p.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppTheme.spacingS),
              Text('${ArStrings.species}: ${d.species.nameAr}'),
              if (d.breed != null) Text('${ArStrings.breed}: ${d.breed!.nameAr}'),
              if (p.sex != null) Text('${ArStrings.sex}: ${p.sex}'),
              if (p.color != null) Text('${ArStrings.color}: ${p.color}'),
              if (p.microchip != null) Text('${ArStrings.microchip}: ${p.microchip}'),
              if (p.notes != null && p.notes!.isNotEmpty) Text('${ArStrings.notes}: ${p.notes}'),
              if (d.species.isEquine) ...[
                const SizedBox(height: AppTheme.spacingL),
                Text(ArStrings.equineFields, style: Theme.of(context).textTheme.titleMedium),
                if (p.passportNo != null) Text('${ArStrings.passportNo}: ${p.passportNo}'),
                if (p.usage != null) Text('${ArStrings.usage}: ${p.usage!.name}'),
                if (d.location != null) Text('${ArStrings.location}: ${d.location!.name}'),
              ],
              const SizedBox(height: AppTheme.spacingXL),
              Text(ArStrings.weightChart, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTheme.spacingS),
              if (state.weightsStatus.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                WeightChart(weights: state.weights),
              const SizedBox(height: AppTheme.spacingXL),
              Text(ArStrings.visits, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTheme.spacingS),
              if (state.visitsStatus.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                VisitTimeline(visits: state.visits, onTap: (v) => context.push('/visits/${v.id}')),
            ],
          );
        },
      ),
    );
  }
}
