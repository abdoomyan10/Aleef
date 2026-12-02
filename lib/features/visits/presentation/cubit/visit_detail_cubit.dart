import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/visits_repository.dart';
import '../../domain/usecases/ensure_draft_invoice_for_visit_usecase.dart';
import '../../domain/usecases/get_visit_usecase.dart';

class VisitDetailState extends Equatable {
  const VisitDetailState({
    this.status = RequestStatus.init,
    this.invoiceStatus = RequestStatus.init,
    this.details,
    this.invoice,
    this.errorMessage,
    this.serviceNote,
  });

  final RequestStatus status;
  final RequestStatus invoiceStatus;
  final VisitDetails? details;
  final Invoice? invoice;
  final String? errorMessage;
  final String? serviceNote;

  VisitDetailState copyWith({
    RequestStatus? status,
    RequestStatus? invoiceStatus,
    VisitDetails? details,
    Invoice? invoice,
    String? errorMessage,
    String? serviceNote,
    bool clearServiceNote = false,
  }) {
    return VisitDetailState(
      status: status ?? this.status,
      invoiceStatus: invoiceStatus ?? this.invoiceStatus,
      details: details ?? this.details,
      invoice: invoice ?? this.invoice,
      errorMessage: errorMessage,
      serviceNote: clearServiceNote ? null : (serviceNote ?? this.serviceNote),
    );
  }

  @override
  List<Object?> get props => [status, invoiceStatus, details, invoice, errorMessage, serviceNote];
}

class VisitDetailCubit extends Cubit<VisitDetailState> {
  VisitDetailCubit({
    required GetVisitUseCase getVisit,
    required EnsureDraftInvoiceForVisitUseCase ensureDraftInvoice,
  }) : _getVisit = getVisit,
       _ensureDraftInvoice = ensureDraftInvoice,
       super(const VisitDetailState());

  final GetVisitUseCase _getVisit;
  final EnsureDraftInvoiceForVisitUseCase _ensureDraftInvoice;

  Future<void> load(int id) async {
    emit(state.copyWith(status: RequestStatus.loading, clearServiceNote: true));
    final result = await _getVisit(id);
    if (isClosed) return;
    result.fold(
      onFailure: (f) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: f.message)),
      onSuccess: (d) => emit(state.copyWith(status: RequestStatus.success, details: d)),
    );
  }

  Future<Invoice?> ensureInvoice() async {
    final visit = state.details?.visit;
    if (visit == null) return null;
    emit(state.copyWith(invoiceStatus: RequestStatus.loading, clearServiceNote: true));
    final result = await _ensureDraftInvoice(
      EnsureDraftInvoiceForVisitParams(visitId: visit.id, ownerId: visit.ownerId),
    );
    if (isClosed) return null;
    return result.fold(
      onFailure: (f) {
        emit(state.copyWith(invoiceStatus: RequestStatus.failed, errorMessage: f.message));
        return null;
      },
      onSuccess: (invoice) {
        emit(state.copyWith(invoiceStatus: RequestStatus.success, invoice: invoice));
        return invoice;
      },
    );
  }

  /// Ensures a draft invoice; invoice line items are not available in domain yet.
  Future<void> noteService(String description) async {
    final invoice = await ensureInvoice();
    if (isClosed || invoice == null) return;
    emit(state.copyWith(serviceNote: description));
  }
}
