import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/quantity.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../domain/usecases/build_shortage_share_text_usecase.dart';
import '../../domain/usecases/list_stock_overview_usecase.dart';
import '../cubit/inventory_cubit.dart';
import '../widgets/stock_badges.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key, this.cubit});

  /// When set (tests), skips creating a new cubit and does not call [load].
  final InventoryCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(value: existing, child: const _InventoryView());
    }
    return BlocProvider(
      create: (_) =>
          InventoryCubit(getIt<ListStockOverviewUseCase>(), getIt<BuildShortageShareTextUseCase>())
            ..load(),
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatefulWidget {
  const _InventoryView();

  @override
  State<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<_InventoryView> {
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
        tooltip: ArStrings.addProduct,
        onPressed: () async {
          await context.push('/inventory/products/new');
          if (context.mounted) await context.read<InventoryCubit>().load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          GradientHeader(
            title: ArStrings.inventory,
            style: GradientHeaderStyle.primary,
            actions: [
              IconButton(
                tooltip: ArStrings.suppliers,
                onPressed: () => context.push('/inventory/suppliers'),
                icon: const Icon(Icons.local_shipping_outlined),
              ),
              IconButton(
                tooltip: ArStrings.shareShortages,
                onPressed: () async {
                  final cubit = context.read<InventoryCubit>();
                  await cubit.prepareShareText();
                  final text = cubit.state.shareText;
                  if (text != null && text.isNotEmpty) {
                    await SharePlus.instance.share(ShareParams(text: text));
                  }
                },
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(tokens.spacingL),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: ArStrings.searchProductsHint,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => context.read<InventoryCubit>().load(query: v),
            ),
          ),
          Expanded(
            child: BlocBuilder<InventoryCubit, InventoryState>(
              builder: (context, state) {
                if (state.status.isLoading && state.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status.isFailed) {
                  return EmptyState(
                    title: state.errorMessage ?? ArStrings.errorGeneric,
                    icon: Icons.error_outline,
                    actionLabel: ArStrings.retry,
                    onAction: () => context.read<InventoryCubit>().load(),
                  );
                }
                if (state.items.isEmpty) {
                  return EmptyState(
                    title: ArStrings.emptyInventory,
                    icon: Icons.inventory_2_outlined,
                    actionLabel: ArStrings.addProduct,
                    onAction: () async {
                      await context.push('/inventory/products/new');
                      if (context.mounted) await context.read<InventoryCubit>().load();
                    },
                  );
                }
                return ListView.separated(
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: tokens.outline),
                  itemBuilder: (context, i) {
                    final item = state.items[i];
                    return ListTile(
                      title: Text(item.product.nameAr),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ArStrings.qtyRemaining}: ${Quantity(item.totalQtyScaled).format()}',
                          ),
                          StockBadgesRow(badges: item.badges),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          final path = switch (v) {
                            'edit' => '/inventory/products/${item.product.id}/edit',
                            'receive' => '/inventory/products/${item.product.id}/receive',
                            'adjust' => '/inventory/products/${item.product.id}/adjust',
                            'movements' => '/inventory/products/${item.product.id}/movements',
                            _ => null,
                          };
                          if (path != null) {
                            await context.push(path);
                            if (context.mounted) await context.read<InventoryCubit>().load();
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: Text(ArStrings.editProduct)),
                          const PopupMenuItem(
                            value: 'receive',
                            child: Text(ArStrings.receiveStock),
                          ),
                          const PopupMenuItem(value: 'adjust', child: Text(ArStrings.adjustStock)),
                          const PopupMenuItem(
                            value: 'movements',
                            child: Text(ArStrings.stockMovements),
                          ),
                        ],
                      ),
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
