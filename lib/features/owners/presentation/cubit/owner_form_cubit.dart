import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/owners_repository.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../../domain/usecases/save_owner_usecase.dart';

class OwnerFormState extends Equatable {
  const OwnerFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.owner,
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final Owner? owner;
  final String? errorMessage;

  OwnerFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    Owner? owner,
    String? errorMessage,
  }) {
    return OwnerFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      owner: owner ?? this.owner,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [loadStatus, saveStatus, owner, errorMessage];
}

class OwnerFormCubit extends Cubit<OwnerFormState> {
  OwnerFormCubit({required GetOwnerUseCase getOwner, required SaveOwnerUseCase saveOwner})
    : _getOwner = getOwner,
      _saveOwner = saveOwner,
      super(const OwnerFormState());

  final GetOwnerUseCase _getOwner;
  final SaveOwnerUseCase _saveOwner;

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

  Future<bool> save(SaveOwnerParams params) async {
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
}
