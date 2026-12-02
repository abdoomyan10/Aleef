import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../domain/usecases/list_owners_usecase.dart';
import '../cubit/owners_list_cubit.dart';

class OwnersListPage extends StatelessWidget {
  const OwnersListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnersListCubit(getIt<ListOwnersUseCase>())..load(),
      child: const _OwnersListView(),
    );
  }
}

class _OwnersListView extends StatefulWidget {
  const _OwnersListView();

  @override
  State<_OwnersListView> createState() => _OwnersListViewState();
}

class _OwnersListViewState extends State<_OwnersListView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/owners/new');
          if (context.mounted) await context.read<OwnersListCubit>().load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          GradientHeader(
            title: ArStrings.owners,
            style: GradientHeaderStyle.primary,
            actions: [
              IconButton(
                tooltip: ArStrings.remindersHealth,
                onPressed: () => context.push('/reminders/health'),
                icon: const Icon(Icons.notifications_active_outlined),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(tokens.spacingL),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: ArStrings.searchHint,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => context.read<OwnersListCubit>().search(v),
            ),
          ),
          Expanded(
            child: BlocBuilder<OwnersListCubit, OwnersListState>(
              builder: (context, state) {
                if (state.status.isLoading && state.owners.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status.isFailed) {
                  return EmptyState(
                    title: state.errorMessage ?? ArStrings.errorGeneric,
                    icon: Icons.error_outline,
                    actionLabel: ArStrings.retry,
                    onAction: () => context.read<OwnersListCubit>().load(),
                  );
                }
                if (state.owners.isEmpty) {
                  return EmptyState(
                    title: ArStrings.emptyOwners,
                    icon: Icons.people_outline,
                    actionLabel: ArStrings.addOwner,
                    onAction: () async {
                      await context.push('/owners/new');
                      if (context.mounted) await context.read<OwnersListCubit>().load();
                    },
                  );
                }
                return ListView.separated(
                  itemCount: state.owners.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: tokens.outline),
                  itemBuilder: (context, index) {
                    final owner = state.owners[index];
                    return ListTile(
                      title: Text(owner.name),
                      subtitle: Text(owner.phone ?? '—'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () async {
                        await context.push('/owners/${owner.id}');
                        if (context.mounted) {
                          await context.read<OwnersListCubit>().load();
                        }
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
