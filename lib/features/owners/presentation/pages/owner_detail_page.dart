import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../patients/domain/usecases/get_patient_usecase.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../../patients/domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../cubit/owner_detail_cubit.dart';
import '../widgets/owner_locations_section.dart';
import '../widgets/owner_notes_expandable.dart';
import '../widgets/owner_patient_grid_card.dart';

class OwnerDetailPage extends StatelessWidget {
  const OwnerDetailPage({super.key, required this.ownerId});

  final int ownerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnerDetailCubit(
        getOwner: getIt<GetOwnerUseCase>(),
        listPatients: getIt<ListPatientsByOwnerUseCase>(),
        listSpecies: getIt<ListSpeciesUseCase>(),
        getPatient: getIt<GetPatientUseCase>(),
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
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/appointments/new?ownerId=$ownerId'),
        icon: const Icon(Icons.event_available_rounded),
        label: const Text(ArStrings.newAppointmentForOwner),
      ),
      body: BlocBuilder<OwnerDetailCubit, OwnerDetailState>(
        builder: (context, state) {
          if (state.status.isLoading && state.owner == null) {
            return const _OwnerDetailSkeleton();
          }
          if (state.status.isFailed || state.owner == null) {
            return EmptyState(
              title: state.errorMessage ?? ArStrings.errorGeneric,
              icon: Icons.error_outline,
              actionLabel: ArStrings.retry,
              onAction: () => context.read<OwnerDetailCubit>().load(ownerId),
            );
          }
          final owner = state.owner!;
          return RefreshIndicator(
            onRefresh: () => context.read<OwnerDetailCubit>().load(ownerId),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: GradientHeader(
                    title: owner.name,
                    leading: IconButton(
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    titleWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          owner.name,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineLarge?.copyWith(color: tokens.onPrimary),
                        ),
                        if (owner.phone != null && owner.phone!.isNotEmpty)
                          Text(
                            owner.phone!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.onPrimary.withValues(alpha: 0.9),
                            ),
                          ),
                        if (owner.phoneAlt != null && owner.phoneAlt!.isNotEmpty)
                          Text(
                            owner.phoneAlt!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: tokens.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                        if (owner.notes != null && owner.notes!.isNotEmpty) ...[
                          SizedBox(height: tokens.spacingS),
                          OwnerNotesExpandable(notes: owner.notes!, onGradient: tokens.onPrimary),
                        ],
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: ArStrings.editOwner,
                        onPressed: () async {
                          await context.push('/owners/$ownerId/edit');
                          if (context.mounted) {
                            await context.read<OwnerDetailCubit>().load(ownerId);
                          }
                        },
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.all(tokens.spacingL),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      ArStrings.patientsOfOwner,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: tokens.spacingM,
                      crossAxisSpacing: tokens.spacingM,
                      childAspectRatio: 0.85,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index == state.patientCards.length) {
                        return AddPatientDashedCard(
                          label: ArStrings.addAnimal,
                          onTap: () async {
                            await context.push('/owners/$ownerId/patients/new');
                            if (context.mounted) {
                              await context.read<OwnerDetailCubit>().load(ownerId);
                            }
                          },
                        );
                      }
                      final card = state.patientCards[index];
                      return OwnerPatientGridCard(
                        vm: card,
                        onTap: () => context.push('/patients/${card.patient.id}'),
                      );
                    }, childCount: state.patientCards.length + 1),
                  ),
                ),
                if (state.showLocations && state.locations.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.all(tokens.spacingL),
                    sliver: SliverToBoxAdapter(
                      child: OwnerLocationsSection(locations: state.locations),
                    ),
                  ),
                SliverToBoxAdapter(child: SizedBox(height: 100.h)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OwnerDetailSkeleton extends StatelessWidget {
  const _OwnerDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListView(
      children: [
        SkeletonBox(height: 160.h, borderRadius: 0),
        Padding(
          padding: EdgeInsets.all(tokens.spacingL),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SkeletonBox(height: 120.h, borderRadius: tokens.radiusCard),
                  ),
                  SizedBox(width: tokens.spacingM),
                  Expanded(
                    child: SkeletonBox(height: 120.h, borderRadius: tokens.radiusCard),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
