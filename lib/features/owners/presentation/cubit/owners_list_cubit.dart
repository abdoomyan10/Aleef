import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/request_status.dart';
import '../../../patients/domain/usecases/list_patients_by_owner_usecase.dart';
import '../../../patients/domain/usecases/list_species_usecase.dart';
import '../../domain/usecases/list_owners_usecase.dart';

enum OwnerSpeciesFilter { all, cats, dogs, horses }

class PatientSummaryVm extends Equatable {
  const PatientSummaryVm({
    required this.id,
    required this.name,
    required this.speciesId,
    required this.speciesName,
    required this.isEquine,
    this.microchip,
    this.birthDate,
  });

  final int id;
  final String name;
  final int speciesId;
  final String speciesName;
  final bool isEquine;
  final String? microchip;
  final DateTime? birthDate;

  @override
  List<Object?> get props => [id, name, speciesId, speciesName, isEquine, microchip, birthDate];
}

class OwnerListVm extends Equatable {
  const OwnerListVm({required this.owner, this.patients = const []});

  final Owner owner;
  final List<PatientSummaryVm> patients;

  String get letterKey {
    final t = owner.name.trim();
    if (t.isEmpty) return '#';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  @override
  List<Object?> get props => [owner, patients];
}

class OwnersListState extends Equatable {
  const OwnersListState({
    this.status = RequestStatus.init,
    this.allVms = const [],
    this.visibleVms = const [],
    this.query = '',
    this.filter = OwnerSpeciesFilter.all,
    this.errorMessage,
  });

  final RequestStatus status;
  final List<OwnerListVm> allVms;
  final List<OwnerListVm> visibleVms;
  final String query;
  final OwnerSpeciesFilter filter;
  final String? errorMessage;

  bool get useLetterHeaders => visibleVms.length > 30;

  OwnersListState copyWith({
    RequestStatus? status,
    List<OwnerListVm>? allVms,
    List<OwnerListVm>? visibleVms,
    String? query,
    OwnerSpeciesFilter? filter,
    String? errorMessage,
  }) {
    return OwnersListState(
      status: status ?? this.status,
      allVms: allVms ?? this.allVms,
      visibleVms: visibleVms ?? this.visibleVms,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, allVms, visibleVms, query, filter, errorMessage];
}

class OwnersListCubit extends Cubit<OwnersListState> {
  OwnersListCubit({
    required ListOwnersUseCase listOwners,
    required ListPatientsByOwnerUseCase listPatients,
    required ListSpeciesUseCase listSpecies,
  }) : _listOwners = listOwners,
       _listPatients = listPatients,
       _listSpecies = listSpecies,
       super(const OwnersListState());

  final ListOwnersUseCase _listOwners;
  final ListPatientsByOwnerUseCase _listPatients;
  final ListSpeciesUseCase _listSpecies;
  Timer? _debounce;

  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final ownersResult = await _listOwners(const ListOwnersParams());
    if (isClosed) return;
    final owners = ownersResult.valueOrNull;
    if (owners == null) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          errorMessage: ownersResult.failureOrNull?.message,
        ),
      );
      return;
    }

    final speciesResult = await _listSpecies(const NoParams());
    if (isClosed) return;
    final speciesMap = <int, SpeciesRow>{
      for (final s in speciesResult.valueOrNull ?? <SpeciesRow>[]) s.id: s,
    };

    final vms = <OwnerListVm>[];
    for (final owner in owners) {
      final patientsResult = await _listPatients(owner.id);
      if (isClosed) return;
      final patients = patientsResult.valueOrNull ?? const <Patient>[];
      final summaries = patients.map((p) {
        final sp = speciesMap[p.speciesId];
        return PatientSummaryVm(
          id: p.id,
          name: p.name,
          speciesId: p.speciesId,
          speciesName: sp?.nameAr ?? '#${p.speciesId}',
          isEquine: sp?.isEquine ?? false,
          microchip: p.microchip,
          birthDate: p.birthDate,
        );
      }).toList();
      vms.add(OwnerListVm(owner: owner, patients: summaries));
    }

    emit(
      state.copyWith(
        status: RequestStatus.success,
        allVms: vms,
        visibleVms: _applyFilters(vms, state.query, state.filter),
        errorMessage: null,
      ),
    );
  }

  void searchDebounced(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setQuery(query);
    });
  }

  void setQuery(String query) {
    final q = query.trim();
    emit(state.copyWith(query: q, visibleVms: _applyFilters(state.allVms, q, state.filter)));
  }

  void setFilter(OwnerSpeciesFilter filter) {
    emit(
      state.copyWith(filter: filter, visibleVms: _applyFilters(state.allVms, state.query, filter)),
    );
  }

  static List<OwnerListVm> _applyFilters(
    List<OwnerListVm> source,
    String query,
    OwnerSpeciesFilter filter,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((vm) {
      if (!_matchesSpecies(vm, filter)) return false;
      if (q.isEmpty) return true;
      return _matchesQuery(vm, q);
    }).toList();
  }

  static bool _matchesSpecies(OwnerListVm vm, OwnerSpeciesFilter filter) {
    if (filter == OwnerSpeciesFilter.all) return true;
    return vm.patients.any((p) {
      final name = p.speciesName.toLowerCase();
      return switch (filter) {
        OwnerSpeciesFilter.all => true,
        OwnerSpeciesFilter.cats => name.contains('قط') || name.contains('cat'),
        OwnerSpeciesFilter.dogs => name.contains('كلب') || name.contains('dog'),
        OwnerSpeciesFilter.horses =>
          p.isEquine || name.contains('خيل') || name.contains('حصان') || name.contains('horse'),
      };
    });
  }

  static bool _matchesQuery(OwnerListVm vm, String q) {
    final o = vm.owner;
    if (o.name.toLowerCase().contains(q)) return true;
    if ((o.phone ?? '').toLowerCase().contains(q)) return true;
    if ((o.phoneAlt ?? '').toLowerCase().contains(q)) return true;
    for (final p in vm.patients) {
      if (p.name.toLowerCase().contains(q)) return true;
      if ((p.microchip ?? '').toLowerCase().contains(q)) return true;
    }
    return false;
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
