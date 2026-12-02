import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/patients_repository.dart';

class PatientsRepositoryImpl implements PatientsRepository {
  PatientsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<List<Patient>>> listByOwner(int ownerId) async {
    try {
      final rows =
          await (_db.select(_db.patients)
                ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.name)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<PatientDetails>> getPatient(int id) async {
    try {
      final patient = await (_db.select(
        _db.patients,
      )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
      if (patient == null) {
        return const Err(NotFoundFailure(message: 'المريض غير موجود'));
      }
      final species = await (_db.select(
        _db.species,
      )..where((t) => t.id.equals(patient.speciesId))).getSingle();
      Breed? breed;
      if (patient.breedId != null) {
        breed = await (_db.select(
          _db.breeds,
        )..where((t) => t.id.equals(patient.breedId!))).getSingleOrNull();
      }
      Location? location;
      if (patient.locationId != null) {
        location = await (_db.select(
          _db.locations,
        )..where((t) => t.id.equals(patient.locationId!))).getSingleOrNull();
      }
      return Success(
        PatientDetails(patient: patient, species: species, breed: breed, location: location),
      );
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Patient>> savePatient(SavePatientParams params) async {
    try {
      if (params.name.trim().isEmpty) {
        throw AppException('اسم المريض مطلوب', code: 'validation');
      }
      final species = await (_db.select(
        _db.species,
      )..where((t) => t.id.equals(params.speciesId))).getSingleOrNull();
      if (species == null) {
        throw NotFoundException('النوع غير موجود');
      }

      final passport = species.isEquine ? params.passportNo : null;
      final usage = species.isEquine ? params.usage : null;
      final locationId = species.isEquine ? params.locationId : null;

      final now = DateTime.now().toUtc();
      late final int id;
      if (params.id == null) {
        id = await _db
            .into(_db.patients)
            .insert(
              PatientsCompanion.insert(
                ownerId: params.ownerId,
                speciesId: params.speciesId,
                breedId: Value(params.breedId),
                name: params.name.trim(),
                sex: Value(params.sex),
                birthDate: Value(params.birthDate),
                color: Value(params.color),
                microchip: Value(params.microchip),
                notes: Value(params.notes),
                passportNo: Value(passport),
                usage: Value(usage),
                locationId: Value(locationId),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        id = params.id!;
        final n =
            await (_db.update(
              _db.patients,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              PatientsCompanion(
                ownerId: Value(params.ownerId),
                speciesId: Value(params.speciesId),
                breedId: Value(params.breedId),
                name: Value(params.name.trim()),
                sex: Value(params.sex),
                birthDate: Value(params.birthDate),
                color: Value(params.color),
                microchip: Value(params.microchip),
                notes: Value(params.notes),
                passportNo: Value(passport),
                usage: Value(usage),
                locationId: Value(locationId),
                updatedAt: Value(now),
              ),
            );
        if (n == 0) throw NotFoundException('المريض غير موجود');
      }
      final row = await (_db.select(_db.patients)..where((t) => t.id.equals(id))).getSingle();
      return Success(row);
    } on AppException catch (e) {
      return Err(Failure(message: e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<SpeciesRow>>> listSpecies() async {
    try {
      final rows = await (_db.select(_db.species)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<Breed>>> listBreeds(int speciesId) async {
    try {
      final rows =
          await (_db.select(_db.breeds)
                ..where((t) => t.speciesId.equals(speciesId))
                ..orderBy([(t) => OrderingTerm.asc(t.nameAr)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<Location>>> listLocations() async {
    try {
      final rows =
          await (_db.select(_db.locations)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.name)]))
              .get();
      return Success(rows);
    } catch (e) {
      return Err(DatabaseFailure(message: e.toString()));
    }
  }
}
