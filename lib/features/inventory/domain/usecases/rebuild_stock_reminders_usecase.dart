import '../../../../core/errors/result.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/inventory_repository.dart';

class RebuildStockRemindersUseCase extends UseCase<int, NoParams> {
  RebuildStockRemindersUseCase(this._repository, this._scheduler);

  final InventoryRepository _repository;
  final ReminderScheduler _scheduler;

  @override
  Future<Result<int>> call(NoParams params) async {
    final result = await _repository.rebuildStockReminders();
    if (result.isSuccess) {
      await _scheduler.rebuildAll();
    }
    return result;
  }
}
