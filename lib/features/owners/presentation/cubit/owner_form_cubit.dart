import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/owners_repository.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../../domain/usecases/list_owners_usecase.dart';
import '../../domain/usecases/save_owner_usecase.dart';

class OwnerFormState extends Equatable {
  const OwnerFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.owner,
    this.errorMessage,
    this.duplicateOwnerName,
    this.nameError,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final Owner? owner;
  final String? errorMessage;
  final String? duplicateOwnerName;
  final String? nameError;

  OwnerFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    Owner? owner,
    String? errorMessage,
    String? duplicateOwnerName,
    bool clearDuplicate = false,
    String? nameError,
    bool clearNameError = false,
  }) {
    return OwnerFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      owner: owner ?? this.owner,
      errorMessage: errorMessage,
      duplicateOwnerName: clearDuplicate ? null : (duplicateOwnerName ?? this.duplicateOwnerName),
      nameError: clearNameError ? null : (nameError ?? this.nameError),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    saveStatus,
    owner,
    errorMessage,
    duplicateOwnerName,
    nameError,
  ];
}

class OwnerFormCubit extends Cubit<OwnerFormState> {
  OwnerFormCubit({
    required GetOwnerUseCase getOwner,
    required SaveOwnerUseCase saveOwner,
    required ListOwnersUseCase listOwners,
  }) : _getOwner = getOwner,
       _saveOwner = saveOwner,
       _listOwners = listOwners,
       super(const OwnerFormState());

  final GetOwnerUseCase _getOwner;
  final SaveOwnerUseCase _saveOwner;
  final ListOwnersUseCase _listOwners;

  Future<void> load(int? id) async {
    if (id == null) {
      emit(state.copyWith(loadStatus: RequestStatus.success));
      return;
    }
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final result = await _getOwner(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (owner) => emit(state.copyWith(loadStatus: RequestStatus.success, owner: owner)),
    );
  }

  void validateName(String name) {
    final trimmed = name.trim();
    emit(
      state.copyWith(
        nameError: trimmed.isEmpty ? 'required' : null,
        clearNameError: trimmed.isNotEmpty,
      ),
    );
  }

  Future<void> checkDuplicatePhone(String phone, {int? excludeId}) async {
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty) {
      emit(state.copyWith(clearDuplicate: true));
      return;
    }
    final result = await _listOwners(const ListOwnersParams());
    if (isClosed) return;
    result.fold(
      onFailure: (_) => emit(state.copyWith(clearDuplicate: true)),
      onSuccess: (owners) {
        Owner? match;
        for (final o in owners) {
          if (excludeId != null && o.id == excludeId) continue;
          if (_normalizePhone(o.phone ?? '') == normalized ||
              _normalizePhone(o.phoneAlt ?? '') == normalized) {
            match = o;
            break;
          }
        }
        if (match == null) {
          emit(state.copyWith(clearDuplicate: true));
        } else {
          emit(state.copyWith(duplicateOwnerName: match.name));
        }
      },
    );
  }

  Future<bool> save(SaveOwnerParams params) async {
    validateName(params.name);
    if (params.name.trim().isEmpty) return false;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _saveOwner(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (owner) {
        emit(state.copyWith(saveStatus: RequestStatus.success, owner: owner));
        return true;
      },
    );
  }

  static String _normalizePhone(String raw) {
    return raw.replaceAll(RegExp(r'[\s\-()]'), '');
  }
}
