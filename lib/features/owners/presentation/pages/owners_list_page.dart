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
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../../patients/domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/list_owners_usecase.dart';
import '../cubit/owners_list_cubit.dart';
import '../widgets/owner_list_card.dart';
import '../widgets/owners_filter_chips.dart';
import '../widgets/owners_search_field.dart';

class OwnersListPage extends StatelessWidget {
  const OwnersListPage({super.key, this.cubit});

  /// Test injection; skips [load] when provided.
  final OwnersListCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(value: existing, child: const _OwnersListView());
    }
    return BlocProvider(
      create: (_) => OwnersListCubit(
        listOwners: getIt<ListOwnersUseCase>(),
        listPatients: getIt<ListPatientsByOwnerUseCase>(),
        listSpecies: getIt<ListSpeciesUseCase>(),
      )..load(),
      child: const _OwnersListView(),
    );
  }
}

class _OwnersListView extends StatefulWidget {
  const _OwnersListView();

  @override
  State<_OwnersListView> createState() => _OwnersListViewState();
}

class _OwnersListViewState extends State<_OwnersListView> with SingleTickerProviderStateMixin {
  final _search = TextEditingController();
  late final AnimationController _stagger;
  var _didStagger = false;

  @override
  void initState() {
    super.initState();
    _stagger = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _search.dispose();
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
      body: Column(
        children: [
          const GradientHeader(
            title: ArStrings.ownersAndPatients,
            style: GradientHeaderStyle.primary,
          ),
          OwnersSearchField(
            controller: _search,
            onChanged: (v) => context.read<OwnersListCubit>().searchDebounced(v),
          ),
          BlocBuilder<OwnersListCubit, OwnersListState>(
            buildWhen: (p, c) => p.filter != c.filter,
            builder: (context, state) {
              return OwnersFilterChips(
                value: state.filter,
                onChanged: (f) => context.read<OwnersListCubit>().setFilter(f),
              );
            },
          ),
          SizedBox(height: tokens.spacingS),
          Expanded(
            child: BlocConsumer<OwnersListCubit, OwnersListState>(
              listenWhen: (p, c) => p.status != c.status,
              listener: (context, state) => _maybeStagger(state.status),
              builder: (context, state) {
                if (state.status.isLoading && state.allVms.isEmpty) {
                  return const _OwnersListSkeleton();
                }
                if (state.status.isFailed && state.allVms.isEmpty) {
                  return EmptyState(
                    title: state.errorMessage ?? ArStrings.errorGeneric,
                    icon: Icons.error_outline,
                    actionLabel: ArStrings.retry,
                    onAction: () => context.read<OwnersListCubit>().load(),
                  );
                }
                if (state.allVms.isEmpty) {
                  return EmptyState(
                    title: ArStrings.emptyOwnersFriendly,
                    icon: Icons.people_outline,
                    actionLabel: ArStrings.addOwner,
                    onAction: () async {
                      await context.push('/owners/new');
                      if (context.mounted) await context.read<OwnersListCubit>().load();
                    },
                  );
                }
                if (state.visibleVms.isEmpty) {
                  return EmptyState(
                    title: ArStrings.searchNoResults,
                    message: ArStrings.searchNoResultsHint,
                    icon: Icons.search_off_rounded,
                    actionLabel: ArStrings.addOwner,
                    onAction: () async {
                      await context.push('/owners/new');
                      if (context.mounted) await context.read<OwnersListCubit>().load();
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<OwnersListCubit>().load(),
                  child: FadeTransition(
                    opacity: _stagger.drive(CurveTween(curve: Curves.easeOut)),
                    child: state.useLetterHeaders
                        ? _LetterGroupedList(state: state)
                        : ListView.builder(
                            padding: EdgeInsets.only(bottom: 88.h),
                            itemCount: state.visibleVms.length,
                            itemBuilder: (context, index) {
                              final vm = state.visibleVms[index];
                              return OwnerListCard(
                                vm: vm,
                                query: state.query,
                                onTap: () async {
                                  await context.push('/owners/${vm.owner.id}');
                                  if (context.mounted) {
                                    await context.read<OwnersListCubit>().load();
                                  }
                                },
                              );
                            },
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterGroupedList extends StatelessWidget {
  const _LetterGroupedList({required this.state});

  final OwnersListState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final groups = <String, List<OwnerListVm>>{};
    for (final vm in state.visibleVms) {
      groups.putIfAbsent(vm.letterKey, () => []).add(vm);
    }
    final letters = groups.keys.toList()..sort();
    return CustomScrollView(
      slivers: [
        for (final letter in letters) ...[
          SliverPersistentHeader(
            pinned: true,
            delegate: _LetterHeaderDelegate(letter: letter, tokens: tokens),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final vm = groups[letter]![index];
              return OwnerListCard(
                vm: vm,
                query: state.query,
                onTap: () async {
                  await context.push('/owners/${vm.owner.id}');
                  if (context.mounted) await context.read<OwnersListCubit>().load();
                },
              );
            }, childCount: groups[letter]!.length),
          ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: 88.h)),
      ],
    );
  }
}

class _LetterHeaderDelegate extends SliverPersistentHeaderDelegate {
  _LetterHeaderDelegate({required this.letter, required this.tokens});

  final String letter;
  final AppTokens tokens;

  @override
  double get minExtent => 32;

  @override
  double get maxExtent => 32;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: tokens.background,
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: Text(letter, style: Theme.of(context).textTheme.labelLarge),
    );
  }

  @override
  bool shouldRebuild(covariant _LetterHeaderDelegate oldDelegate) => oldDelegate.letter != letter;
}

class _OwnersListSkeleton extends StatelessWidget {
  const _OwnersListSkeleton();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListView(
      padding: EdgeInsets.all(tokens.spacingL),
      children: [
        for (var i = 0; i < 6; i++) ...[
          SkeletonBox(height: 88.h, borderRadius: tokens.radiusCard),
          SizedBox(height: tokens.spacingM),
        ],
      ],
    );
  }
}
