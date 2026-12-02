import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/patients_repository.dart';
import '../../domain/usecases/get_patient_usecase.dart';
import '../../domain/usecases/list_breeds_usecase.dart';
import '../../domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/save_patient_usecase.dart';
import '../../../../core/usecase/usecase.dart';

class PatientFormState extends Equatable {
  const PatientFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.details,
    this.species = const [],
    this.breeds = const [],
    this.selectedSpeciesId,
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final PatientDetails? details;
  final List<SpeciesRow> species;
  final List<Breed> breeds;
  final int? selectedSpeciesId;
  final String? errorMessage;

  bool get isEquineSelected {
    final id = selectedSpeciesId;
    if (id == null) return false;
    return species.any((s) => s.id == id && s.isEquine);
  }

  PatientFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    PatientDetails? details,
    List<SpeciesRow>? species,
    List<Breed>? breeds,
    int? selectedSpeciesId,
    String? errorMessage,
    bool clearSelectedSpecies = false,
  }) {
    return PatientFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      details: details ?? this.details,
      species: species ?? this.species,
      breeds: breeds ?? this.breeds,
      selectedSpeciesId: clearSelectedSpecies
          ? selectedSpeciesId
          : (selectedSpeciesId ?? this.selectedSpeciesId),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    saveStatus,
    details,
    species,
    breeds,
    selectedSpeciesId,
    errorMessage,
  ];
}

class PatientFormCubit extends Cubit<PatientFormState> {
  PatientFormCubit({
    required GetPatientUseCase getPatient,
    required SavePatientUseCase savePatient,
    required ListSpeciesUseCase listSpecies,
    required ListBreedsUseCase listBreeds,
  }) : _getPatient = getPatient,
       _savePatient = savePatient,
       _listSpecies = listSpecies,
       _listBreeds = listBreeds,
       super(const PatientFormState());

  final GetPatientUseCase _getPatient;
  final SavePatientUseCase _savePatient;
  final ListSpeciesUseCase _listSpecies;
  final ListBreedsUseCase _listBreeds;

  Future<void> load({int? patientId}) async {
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final speciesResult = await _listSpecies(const NoParams());
    if (isClosed) return;
    final species = speciesResult.valueOrNull ?? [];
    if (patientId == null) {
      emit(
        state.copyWith(
          loadStatus: RequestStatus.success,
          species: species,
          selectedSpeciesId: species.isNotEmpty ? species.first.id : null,
        ),
      );
      if (species.isNotEmpty) {
        await selectSpecies(species.first.id);
      }
      return;
    }

    final detailsResult = await _getPatient(patientId);
    if (isClosed) return;
    final details = detailsResult.valueOrNull;
    if (details == null) {
      emit(
        state.copyWith(
          loadStatus: RequestStatus.failed,
          errorMessage: detailsResult.failureOrNull?.message,
          species: species,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        loadStatus: RequestStatus.success,
        details: details,
        species: species,
        selectedSpeciesId: details.patient.speciesId,
      ),
    );
    await selectSpecies(details.patient.speciesId);
  }

  Future<void> selectSpecies(int speciesId) async {
    emit(state.copyWith(selectedSpeciesId: speciesId, clearSelectedSpecies: true));
    final breedsResult = await _listBreeds(speciesId);
    if (isClosed) return;
    emit(state.copyWith(breeds: breedsResult.valueOrNull ?? []));
  }

  Future<bool> save(SavePatientParams params) async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _savePatient(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (_) {
        emit(state.copyWith(saveStatus: RequestStatus.success));
        return true;
      },
    );
  }
}
