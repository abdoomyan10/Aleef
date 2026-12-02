import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/list_owners_usecase.dart';

class OwnersListState extends Equatable {
  const OwnersListState({
    this.status = RequestStatus.init,
    this.owners = const [],
    this.query = '',
    this.errorMessage,
  });

  final RequestStatus status;
  final List<Owner> owners;
  final String query;
  final String? errorMessage;

  OwnersListState copyWith({
    RequestStatus? status,
    List<Owner>? owners,
    String? query,
    String? errorMessage,
  }) {
    return OwnersListState(
      status: status ?? this.status,
      owners: owners ?? this.owners,
      query: query ?? this.query,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, owners, query, errorMessage];
}

class OwnersListCubit extends Cubit<OwnersListState> {
  OwnersListCubit(this._listOwners) : super(const OwnersListState());

  final ListOwnersUseCase _listOwners;

  Future<void> load({String? query}) async {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.loading, query: query ?? state.query));
    final result = await _listOwners(ListOwnersParams(query: query ?? state.query));
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (owners) => emit(state.copyWith(status: RequestStatus.success, owners: owners)),
    );
  }

  Future<void> search(String query) => load(query: query);
}
