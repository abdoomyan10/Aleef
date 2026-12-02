import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/errors/failure.dart';
import 'package:template/core/errors/result.dart';
import 'package:template/core/usecase/usecase.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/build_shortage_share_text_usecase.dart';
import 'package:template/features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import 'package:template/features/inventory/presentation/cubit/inventory_cubit.dart';

class _MockList extends Mock implements ListStockOverviewUseCase {}

class _MockShare extends Mock implements BuildShortageShareTextUseCase {}

void main() {
  late _MockList list;
  late _MockShare share;

  setUp(() {
    list = _MockList();
    share = _MockShare();
    registerFallbackValue(const ListStockOverviewParams());
    registerFallbackValue(const NoParams());
  });

  blocTest<InventoryCubit, InventoryState>(
    'load emits loading then success',
    build: () {
      when(() => list(any())).thenAnswer((_) async => const Success(<ProductStockOverview>[]));
      return InventoryCubit(list, share);
    },
    act: (c) => c.load(),
    expect: () => [
      isA<InventoryState>().having((s) => s.status, 'status', RequestStatus.loading),
      isA<InventoryState>().having((s) => s.status, 'status', RequestStatus.success),
    ],
  );

  blocTest<InventoryCubit, InventoryState>(
    'load emits failed on error',
    build: () {
      when(() => list(any())).thenAnswer((_) async => const Err(DatabaseFailure(message: 'x')));
      return InventoryCubit(list, share);
    },
    act: (c) => c.load(),
    expect: () => [
      isA<InventoryState>().having((s) => s.status, 'status', RequestStatus.loading),
      isA<InventoryState>().having((s) => s.status, 'status', RequestStatus.failed),
    ],
  );
}
