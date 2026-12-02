import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';

class SaveOwnerParams {
  const SaveOwnerParams({this.id, required this.name, this.phone, this.phoneAlt, this.notes});

  final int? id;
  final String name;
  final String? phone;
  final String? phoneAlt;
  final String? notes;
}

abstract class OwnersRepository {
  Future<Result<List<Owner>>> listOwners({String? query});
  Future<Result<Owner>> getOwner(int id);
  Future<Result<Owner>> saveOwner(SaveOwnerParams params);
  Future<Result<bool>> softDeleteOwner(int id);
}
