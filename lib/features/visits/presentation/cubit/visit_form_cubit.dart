import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/visits_repository.dart';
import '../../domain/usecases/get_visit_usecase.dart';
import '../../domain/usecases/save_visit_usecase.dart';
import '../../domain/usecases/suggest_visit_text_usecase.dart';

class VisitFormState extends Equatable {
  const VisitFormState({
    this.loadStatus = RequestStatus.init,
    this.saveStatus = RequestStatus.init,
    this.suggestStatus = RequestStatus.init,
    this.details,
    this.suggestion,
    this.errorMessage,
  });

  final RequestStatus loadStatus;
  final RequestStatus saveStatus;
  final RequestStatus suggestStatus;
  final VisitDetails? details;
  final VisitTextSuggestion? suggestion;
  final String? errorMessage;

  VisitFormState copyWith({
    RequestStatus? loadStatus,
    RequestStatus? saveStatus,
    RequestStatus? suggestStatus,
    VisitDetails? details,
    VisitTextSuggestion? suggestion,
    String? errorMessage,
  }) {
    return VisitFormState(
      loadStatus: loadStatus ?? this.loadStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      suggestStatus: suggestStatus ?? this.suggestStatus,
      details: details ?? this.details,
      suggestion: suggestion,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    saveStatus,
    suggestStatus,
    details,
    suggestion,
    errorMessage,
  ];
}

class VisitFormCubit extends Cubit<VisitFormState> {
  VisitFormCubit({
    required SaveVisitUseCase saveVisit,
    required GetVisitUseCase getVisit,
    required SuggestVisitTextUseCase suggestVisitText,
  }) : _saveVisit = saveVisit,
       _getVisit = getVisit,
       _suggestVisitText = suggestVisitText,
       super(const VisitFormState());

  final SaveVisitUseCase _saveVisit;
  final GetVisitUseCase _getVisit;
  final SuggestVisitTextUseCase _suggestVisitText;

  Future<void> load(int? id) async {
    if (id == null) {
      emit(state.copyWith(loadStatus: RequestStatus.success));
      return;
    }
    emit(state.copyWith(loadStatus: RequestStatus.loading));
    final result = await _getVisit(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(loadStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (d) => emit(state.copyWith(loadStatus: RequestStatus.success, details: d)),
    );
  }

  Future<void> suggest(int patientId) async {
    emit(state.copyWith(suggestStatus: RequestStatus.loading));
    final result = await _suggestVisitText(patientId);
    if (isClosed) return;
    result.fold(
      onFailure: (f) =>
          emit(state.copyWith(suggestStatus: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (s) => emit(state.copyWith(suggestStatus: RequestStatus.success, suggestion: s)),
    );
  }

  Future<bool> save(SaveVisitParams params) async {
    if (state.saveStatus.isLoading) return false;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _saveVisit(params);
    if (isClosed) return false;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(saveStatus: RequestStatus.failed, errorMessage: f.message));
        return false;
      },
      onSuccess: (d) {
        emit(state.copyWith(saveStatus: RequestStatus.success, details: d));
        return true;
      },
    );
  }
}
