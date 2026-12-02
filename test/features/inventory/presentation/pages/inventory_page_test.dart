import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/l10n/ar_strings.dart';
import 'package:template/core/usecase/usecase.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/build_shortage_share_text_usecase.dart';
import 'package:template/features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import 'package:template/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:template/features/inventory/presentation/pages/inventory_page.dart';

import '../../../../helpers/pump_app.dart';

class _MockList extends Mock implements ListStockOverviewUseCase {}

class _MockShare extends Mock implements BuildShortageShareTextUseCase {}

Product _product({int id = 1, String name = 'أموكسيسيلين'}) {
  final now = DateTime(2024, 1, 1);
  return Product(
    createdAt: now,
    updatedAt: now,
    id: id,
    nameAr: name,
    baseUnit: 'ml',
    sellPriceMinor: 100,
    reorderLevelQty: 0,
    requiresPrescription: false,
    isVaccine: false,
  );
}

ProductStockOverview _overview() => ProductStockOverview(
  product: _product(),
  totalQtyScaled: 500,
  batches: const [],
  badges: const [],
);

void main() {
  late _MockList list;
  late _MockShare share;

  setUp(() {
    list = _MockList();
    share = _MockShare();
    registerFallbackValue(const ListStockOverviewParams());
    registerFallbackValue(const NoParams());
  });

  InventoryCubit buildCubit() => InventoryCubit(list, share);

  testWidgets('shows loading indicator', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const InventoryState(status: RequestStatus.loading));
    await pumpApp(tester, InventoryPage(cubit: cubit));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows empty inventory message', (tester) async {
    final cubit = buildCubit();
    cubit.emit(const InventoryState(status: RequestStatus.success, items: []));
    await pumpApp(tester, InventoryPage(cubit: cubit));
    await tester.pump();
    expect(find.text(ArStrings.emptyInventory), findsOneWidget);
    await cubit.close();
  });

  testWidgets('shows product row when data present', (tester) async {
    final cubit = buildCubit();
    cubit.emit(InventoryState(status: RequestStatus.success, items: [_overview()]));
    await pumpApp(tester, InventoryPage(cubit: cubit));
    await tester.pump();
    expect(find.text('أموكسيسيلين'), findsOneWidget);
    await cubit.close();
  });
}
