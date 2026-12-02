import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../cubit/owner_detail_cubit.dart';

class OwnerDetailPage extends StatelessWidget {
  const OwnerDetailPage({super.key, required this.ownerId});

  final int ownerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnerDetailCubit(
        getOwner: getIt<GetOwnerUseCase>(),
        listPatients: getIt<ListPatientsByOwnerUseCase>(),
      )..load(ownerId),
      child: _OwnerDetailView(ownerId: ownerId),
    );
  }
}

class _OwnerDetailView extends StatelessWidget {
  const _OwnerDetailView({required this.ownerId});
  final int ownerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(ArStrings.ownerDetails),
        actions: [
          IconButton(
            tooltip: ArStrings.editOwner,
            onPressed: () async {
              await context.push('/owners/$ownerId/edit');
              if (context.mounted) {
                await context.read<OwnerDetailCubit>().load(ownerId);
              }
            },
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/owners/$ownerId/patients/new');
          if (context.mounted) {
            await context.read<OwnerDetailCubit>().load(ownerId);
          }
        },
        child: const Icon(Icons.pets),
      ),
      body: BlocBuilder<OwnerDetailCubit, OwnerDetailState>(
        builder: (context, state) {
          if (state.status.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status.isFailed || state.owner == null) {
            return Center(child: Text(state.errorMessage ?? ArStrings.errorGeneric));
          }
          final owner = state.owner!;
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              Text(owner.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppTheme.spacingS),
              Text('${ArStrings.phone}: ${owner.phone ?? '—'}'),
              if (owner.phoneAlt != null && owner.phoneAlt!.isNotEmpty)
                Text('${ArStrings.phoneAlt}: ${owner.phoneAlt}'),
              if (owner.notes != null && owner.notes!.isNotEmpty) ...[
                const SizedBox(height: AppTheme.spacingS),
                Text('${ArStrings.notes}: ${owner.notes}'),
              ],
              const SizedBox(height: AppTheme.spacingXL),
              Text(ArStrings.patientsOfOwner, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTheme.spacingM),
              if (state.patients.isEmpty)
                const Text(ArStrings.emptyPatients)
              else
                ...state.patients.map(
                  (p) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(p.name),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => context.push('/patients/${p.id}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
