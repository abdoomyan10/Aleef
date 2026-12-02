import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/request_status.dart';
import '../../../patients/domain/patient_age.dart';
import '../../../patients/domain/usecases/get_patient_usecase.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../../patients/domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/get_owner_usecase.dart';

class OwnerPatientCardVm extends Equatable {
  const OwnerPatientCardVm({
    required this.patient,
    required this.speciesName,
    required this.isEquine,
    this.breedName,
    this.ageLabel,
    this.location,
  });

  final Patient patient;
  final String speciesName;
  final bool isEquine;
  final String? breedName;
  final String? ageLabel;
  final Location? location;

  @override
  List<Object?> get props => [patient, speciesName, isEquine, breedName, ageLabel, location];
}

class OwnerDetailState extends Equatable {
  const OwnerDetailState({
    this.status = RequestStatus.init,
    this.owner,
    this.patientCards = const [],
    this.locations = const [],
    this.errorMessage,
  });

  final RequestStatus status;
  final Owner? owner;
  final List<OwnerPatientCardVm> patientCards;
  final List<Location> locations;
  final String? errorMessage;

  bool get showLocations {
    if (locations.isNotEmpty) return true;
    return patientCards.any((p) => p.isEquine);
  }

  OwnerDetailState copyWith({
    RequestStatus? status,
    Owner? owner,
    List<OwnerPatientCardVm>? patientCards,
    List<Location>? locations,
    String? errorMessage,
  }) {
    return OwnerDetailState(
      status: status ?? this.status,
      owner: owner ?? this.owner,
      patientCards: patientCards ?? this.patientCards,
      locations: locations ?? this.locations,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, owner, patientCards, locations, errorMessage];
}

class OwnerDetailCubit extends Cubit<OwnerDetailState> {
  OwnerDetailCubit({
    required GetOwnerUseCase getOwner,
    required ListPatientsByOwnerUseCase listPatients,
    required ListSpeciesUseCase listSpecies,
    required GetPatientUseCase getPatient,
  }) : _getOwner = getOwner,
       _listPatients = listPatients,
       _listSpecies = listSpecies,
       _getPatient = getPatient,
       super(const OwnerDetailState());

  final GetOwnerUseCase _getOwner;
  final ListPatientsByOwnerUseCase _listPatients;
  final ListSpeciesUseCase _listSpecies;
  final GetPatientUseCase _getPatient;

  Future<void> load(int ownerId) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final ownerResult = await _getOwner(ownerId);
    if (isClosed) return;
    final owner = ownerResult.valueOrNull;
    if (owner == null) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          errorMessage: ownerResult.failureOrNull?.message,
        ),
      );
      return;
    }

    final patientsResult = await _listPatients(ownerId);
    if (isClosed) return;
    final patients = patientsResult.valueOrNull;
    if (patients == null) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          owner: owner,
          errorMessage: patientsResult.failureOrNull?.message,
        ),
      );
      return;
    }

    final speciesResult = await _listSpecies(const NoParams());
    if (isClosed) return;
    final speciesMap = {for (final s in speciesResult.valueOrNull ?? <SpeciesRow>[]) s.id: s};

    final cards = <OwnerPatientCardVm>[];
    final locationsById = <int, Location>{};
    for (final p in patients) {
      final sp = speciesMap[p.speciesId];
      String? breedName;
      Location? location;
      final details = await _getPatient(p.id);
      details.fold(
        onFailure: (_) {},
        onSuccess: (d) {
          breedName = d.breed?.nameAr;
          location = d.location;
          if (d.location != null) locationsById[d.location!.id] = d.location!;
        },
      );
      if (isClosed) return;
      cards.add(
        OwnerPatientCardVm(
          patient: p,
          speciesName: sp?.nameAr ?? '#${p.speciesId}',
          isEquine: sp?.isEquine ?? false,
          breedName: breedName,
          ageLabel: p.birthDate == null ? null : PatientAge.formatAge(p.birthDate!),
          location: location,
        ),
      );
    }

    emit(
      state.copyWith(
        status: RequestStatus.success,
        owner: owner,
        patientCards: cards,
        locations: locationsById.values.toList(),
        errorMessage: null,
      ),
    );
  }
}
