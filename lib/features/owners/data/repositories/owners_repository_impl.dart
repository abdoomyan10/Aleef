import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/owners_repository.dart';

class OwnersRepositoryImpl implements OwnersRepository {
  OwnersRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<List<Owner>>> listOwners({String? query}) async {
    try {
      final q = _db.select(_db.owners)..where((t) => t.deletedAt.isNull());
      final trimmed = query?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        q.where(
          (t) =>
              t.name.like('%$trimmed%') |
              t.phone.like('%$trimmed%') |
              t.phoneAlt.like('%$trimmed%'),
        );
      }
      q.orderBy([(t) => OrderingTerm.asc(t.name)]);
      return Success(await q.get());
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Owner>> getOwner(int id) async {
    try {
      final row = await (_db.select(
        _db.owners,
      )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
      if (row == null) {
        return const Err(NotFoundFailure(message: 'المالك غير موجود'));
      }
      return Success(row);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Owner>> saveOwner(SaveOwnerParams params) async {
    try {
      final now = DateTime.now().toUtc();
      if (params.name.trim().isEmpty) {
        throw AppException('الاسم مطلوب', code: 'validation');
      }
      late final int id;
      if (params.id == null) {
        id = await _db
            .into(_db.owners)
            .insert(
              OwnersCompanion.insert(
                name: params.name.trim(),
                phone: Value(params.phone?.trim()),
                phoneAlt: Value(params.phoneAlt?.trim()),
                notes: Value(params.notes?.trim()),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        id = params.id!;
        final updated =
            await (_db.update(
              _db.owners,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              OwnersCompanion(
                name: Value(params.name.trim()),
                phone: Value(params.phone?.trim()),
                phoneAlt: Value(params.phoneAlt?.trim()),
                notes: Value(params.notes?.trim()),
                updatedAt: Value(now),
              ),
            );
        if (updated == 0) {
          throw NotFoundException('المالك غير موجود');
        }
      }
      final owner = await (_db.select(_db.owners)..where((t) => t.id.equals(id))).getSingle();
      return Success(owner);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> softDeleteOwner(int id) async {
    try {
      final now = DateTime.now().toUtc();
      final n = await (_db.update(_db.owners)..where((t) => t.id.equals(id))).write(
        OwnersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      if (n == 0) {
        return const Err(NotFoundFailure(message: 'المالك غير موجود'));
      }
      return const Success(true);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }
}
