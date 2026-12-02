import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/errors/result.dart';

class PatientDetails {
  const PatientDetails({required this.patient, required this.species, this.breed, this.location});

  final Patient patient;
  final SpeciesRow species;
  final Breed? breed;
  final Location? location;
}

class SavePatientParams {
  const SavePatientParams({
    this.id,
    required this.ownerId,
    required this.speciesId,
    this.breedId,
    required this.name,
    this.sex,
    this.birthDate,
    this.color,
    this.microchip,
    this.notes,
    this.passportNo,
    this.usage,
    this.locationId,
  });

  final int? id;
  final int ownerId;
  final int speciesId;
  final int? breedId;
  final String name;
  final String? sex;
  final DateTime? birthDate;
  final String? color;
  final String? microchip;
  final String? notes;
  final String? passportNo;
  final HorseUsage? usage;
  final int? locationId;
}

abstract class PatientsRepository {
  Future<Result<List<Patient>>> listByOwner(int ownerId);
  Future<Result<PatientDetails>> getPatient(int id);
  Future<Result<Patient>> savePatient(SavePatientParams params);
  Future<Result<List<SpeciesRow>>> listSpecies();
  Future<Result<List<Breed>>> listBreeds(int speciesId);
  Future<Result<List<Location>>> listLocations();
}
