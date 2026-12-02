import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class AdjustStockUseCase extends UseCase<AdjustStockResult, AdjustStockParams> {
  AdjustStockUseCase(this._repository, this._scheduler);

  final InventoryRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<AdjustStockResult>> call(AdjustStockParams params) async {
    final result = await _repository.adjustStock(params);
    if (result.isSuccess) {
      await _repository.rebuildStockReminders();
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
