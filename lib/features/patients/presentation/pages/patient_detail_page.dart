import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../../../appointments/domain/usecases/list_appointments_usecase.dart';
import '../../../visits/domain/usecases/get_visit_usecase.dart';
import '../../../visits/domain/usecases/list_patient_visits_usecase.dart';
import '../../../visits/domain/usecases/list_patient_weights_usecase.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../cubit/patient_detail_cubit.dart';
import '../widgets/patient_hero_header.dart';
import '../widgets/patient_info_tab.dart';
import '../widgets/patient_overview_tab.dart';
import '../widgets/patient_quick_actions.dart';
import '../widgets/patient_visits_tab.dart';
import '../widgets/patient_weight_tab.dart';

class PatientDetailPage extends StatelessWidget {
  const PatientDetailPage({super.key, required this.patientId, this.cubit});

  final int patientId;
  final PatientDetailCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(
        value: existing,
        child: _PatientDetailView(patientId: patientId),
      );
    }
    return BlocProvider(
      create: (_) => PatientDetailCubit(
        getPatient: getIt<GetPatientUseCase>(),
        listVisits: getIt<ListPatientVisitsUseCase>(),
        listWeights: getIt<ListPatientWeightsUseCase>(),
        listAppointments: getIt<ListAppointmentsUseCase>(),
        getVisit: getIt<GetVisitUseCase>(),
      )..load(patientId),
      child: _PatientDetailView(patientId: patientId),
    );
  }
}

class _PatientDetailView extends StatefulWidget {
  const _PatientDetailView({required this.patientId});
  final int patientId;

  @override
  State<_PatientDetailView> createState() => _PatientDetailViewState();
}

class _PatientDetailViewState extends State<_PatientDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _scroll = ScrollController();
  var _collapsed = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final next = _scroll.hasClients && _scroll.offset > 160;
    if (next != _collapsed) setState(() => _collapsed = next);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      body: BlocBuilder<PatientDetailCubit, PatientDetailState>(
        builder: (context, state) {
          if (state.status.isLoading && state.details == null) {
            return const _PatientDetailSkeleton();
          }
          if (state.status.isFailed || state.details == null) {
            return EmptyState(
              title: state.errorMessage ?? ArStrings.errorGeneric,
              icon: Icons.error_outline,
              actionLabel: ArStrings.retry,
              onAction: () => context.read<PatientDetailCubit>().load(widget.patientId),
            );
          }
          final d = state.details!;
          final ownerId = d.patient.ownerId;
          return Column(
            children: [
              AnimatedCrossFade(
                duration: tokens.durationFast,
                crossFadeState: _collapsed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: PatientHeroHeader(
                  details: d,
                  ageLabel: state.ageLabel,
                  lastWeightKg: state.lastWeight == null
                      ? null
                      : state.lastWeight!.weightGrams / 1000.0,
                  onEdit: () => _edit(context, ownerId),
                ),
                secondChild: Material(
                  color: tokens.surface,
                  elevation: 1,
                  child: SafeArea(
                    bottom: false,
                    child: ListTile(
                      leading: SpeciesAvatar(
                        speciesName: d.species.nameAr,
                        isEquine: d.species.isEquine,
                        size: 40,
                      ),
                      title: Text(d.patient.name),
                      trailing: IconButton(
                        tooltip: ArStrings.editPatient,
                        onPressed: () => _edit(context, ownerId),
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: NestedScrollView(
                  controller: _scroll,
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
                    SliverToBoxAdapter(
                      child: PatientQuickActions(
                        onVisit: () async {
                          await context.push(
                            '/patients/${widget.patientId}/visits/new'
                            '?ownerId=$ownerId&equine=${d.species.isEquine}',
                          );
                          if (context.mounted) {
                            await context.read<PatientDetailCubit>().load(widget.patientId);
                          }
                        },
                        onAppointment: () => context.push(
                          '/appointments/new?ownerId=$ownerId&patientId=${widget.patientId}',
                        ),
                        onDispense: () => context.push(
                          '/pharmacy/dispense?patientId=${widget.patientId}&ownerId=$ownerId',
                        ),
                        onDose: () => context.push('/pharmacy/dose-calculator'),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: tokens.spacingL)),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _TabBarDelegate(controller: _tabs, tokens: tokens),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabs,
                    children: [
                      PatientOverviewTab(
                        details: d,
                        lastVisit: state.lastVisit,
                        nextAppointment: state.nextAppointment,
                        lastWeight: state.lastWeight,
                      ),
                      PatientVisitsTab(
                        visits: state.visits,
                        expandedVisitId: state.expandedVisitId,
                        expandedDetails: state.expandedVisitDetails,
                        onToggle: (id) =>
                            context.read<PatientDetailCubit>().toggleVisitExpanded(id),
                        onOpenVisit: (v) => context.push('/visits/${v.id}'),
                      ),
                      PatientWeightTab(weights: state.weights),
                      PatientInfoTab(details: d),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _edit(BuildContext context, int ownerId) async {
    await context.push('/owners/$ownerId/patients/${widget.patientId}/edit');
    if (context.mounted) {
      await context.read<PatientDetailCubit>().load(widget.patientId);
    }
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate({required this.controller, required this.tokens});

  final TabController controller;
  final AppTokens tokens;

  @override
  double get minExtent => 52;

  @override
  double get maxExtent => 52;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: tokens.background,
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      alignment: Alignment.center,
      child: Material(
        color: tokens.surfaceHigh,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        child: TabBar(
          controller: controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicator: BoxDecoration(
            color: tokens.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(tokens.radiusPill),
          ),
          labelColor: tokens.primary,
          unselectedLabelColor: tokens.textSecondary,
          tabs: const [
            Tab(text: ArStrings.tabOverview),
            Tab(text: ArStrings.tabVisits),
            Tab(text: ArStrings.tabWeight),
            Tab(text: ArStrings.tabInfo),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

class _PatientDetailSkeleton extends StatelessWidget {
  const _PatientDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListView(
      children: [
        SkeletonBox(height: 280.h, borderRadius: 0),
        Padding(
          padding: EdgeInsets.all(tokens.spacingL),
          child: Column(
            children: [
              SkeletonBox(height: 64.h, borderRadius: tokens.radiusPill),
              SizedBox(height: tokens.spacingL),
              SkeletonBox(height: 120.h, borderRadius: tokens.radiusCard),
            ],
          ),
        ),
      ],
    );
  }
}
