import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class ReceiveStockUseCase extends UseCase<ReceiveStockResult, ReceiveStockParams> {
  ReceiveStockUseCase(this._repository, this._scheduler);

  final InventoryRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<ReceiveStockResult>> call(ReceiveStockParams params) async {
    final result = await _repository.receiveStock(params);
    if (result.isSuccess) {
      await _repository.rebuildStockReminders();
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
