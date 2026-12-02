import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../cubit/patient_detail_cubit.dart';

class PatientDetailPage extends StatelessWidget {
  const PatientDetailPage({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientDetailCubit(getIt<GetPatientUseCase>())..load(patientId),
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
      body: BlocBuilder<PatientDetailCubit, PatientDetailState>(
        builder: (context, state) {
          if (state.status.isLoading) {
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
            ],
          );
        },
      ),
    );
  }
}
