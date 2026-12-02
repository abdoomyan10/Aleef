import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(ArStrings.owners),
        actions: [
          IconButton(
            tooltip: ArStrings.remindersHealth,
            onPressed: () => context.push('/reminders/health'),
            icon: const Icon(Icons.notifications_active_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/owners/new');
          if (context.mounted) await context.read<OwnersListCubit>().load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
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
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage ?? ArStrings.errorGeneric),
                        const SizedBox(height: AppTheme.spacingM),
                        ElevatedButton(
                          onPressed: () => context.read<OwnersListCubit>().load(),
                          child: const Text(ArStrings.retry),
                        ),
                      ],
                    ),
                  );
                }
                if (state.owners.isEmpty) {
                  return const Center(child: Text(ArStrings.emptyOwners));
                }
                return ListView.separated(
                  itemCount: state.owners.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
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
