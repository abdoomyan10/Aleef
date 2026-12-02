import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/tables/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/usecases/ensure_draft_invoice_for_visit_usecase.dart';
import '../../domain/usecases/get_visit_usecase.dart';
import '../cubit/visit_detail_cubit.dart';

class VisitDetailPage extends StatelessWidget {
  const VisitDetailPage({super.key, required this.visitId});

  final int visitId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VisitDetailCubit(
        getVisit: getIt<GetVisitUseCase>(),
        ensureDraftInvoice: getIt<EnsureDraftInvoiceForVisitUseCase>(),
      )..load(visitId),
      child: _VisitDetailView(visitId: visitId),
    );
  }
}

class _VisitDetailView extends StatelessWidget {
  const _VisitDetailView({required this.visitId});

  final int visitId;

  Future<void> _addService(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(ArStrings.addService),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: ArStrings.serviceDescription),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(ArStrings.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text(ArStrings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty || !context.mounted) return;
    await context.read<VisitDetailCubit>().noteService(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.visitDetails)),
      body: BlocConsumer<VisitDetailCubit, VisitDetailState>(
        listenWhen: (p, c) =>
            p.serviceNote != c.serviceNote ||
            (p.invoice != c.invoice && c.invoice != null && c.serviceNote == null),
        listener: (context, state) {
          if (state.serviceNote != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${ArStrings.serviceNoted} (${state.serviceNote})')),
            );
          } else if (state.invoice != null && state.invoiceStatus.isSuccess) {
            final inv = state.invoice!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${ArStrings.draftInvoice} #${inv.id} — ${ArStrings.invoiceSummary}: ${inv.totalMinor}',
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status.isFailed || state.details == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? ArStrings.errorGeneric),
                  const SizedBox(height: AppTheme.spacingM),
                  ElevatedButton(
                    onPressed: () => context.read<VisitDetailCubit>().load(visitId),
                    child: const Text(ArStrings.retry),
                  ),
                ],
              ),
            );
          }
          final v = state.details!.visit;
          final fmt = DateFormat('yyyy-MM-dd HH:mm');
          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              Text(
                fmt.format(v.visitedAt.toLocal()),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(v.kind == VisitKind.field ? ArStrings.fieldVisit : ArStrings.clinicVisit),
              if (v.chiefComplaint != null)
                Text('${ArStrings.chiefComplaint}: ${v.chiefComplaint}'),
              if (v.examination != null) Text('${ArStrings.examination}: ${v.examination}'),
              if (v.diagnosis != null) Text('${ArStrings.diagnosis}: ${v.diagnosis}'),
              if (v.treatment != null) Text('${ArStrings.treatment}: ${v.treatment}'),
              if (v.notes != null) Text('${ArStrings.notes}: ${v.notes}'),
              if (state.errorMessage != null) ...[
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppTheme.spacingXL),
              Wrap(
                spacing: AppTheme.spacingS,
                runSpacing: AppTheme.spacingS,
                children: [
                  ElevatedButton(
                    onPressed: () => context.push(
                      '/pharmacy/dispense?visitId=${v.id}&patientId=${v.patientId}&ownerId=${v.ownerId}',
                    ),
                    child: const Text(ArStrings.dispenseDrug),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text(ArStrings.vaccineComingSoon)));
                    },
                    child: const Text(ArStrings.giveVaccine),
                  ),
                  OutlinedButton(
                    onPressed: () => _addService(context),
                    child: const Text(ArStrings.addService),
                  ),
                  OutlinedButton(
                    onPressed: state.invoiceStatus.isLoading
                        ? null
                        : () => context.read<VisitDetailCubit>().ensureInvoice(),
                    child: const Text(ArStrings.createInvoice),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push(
                      '/pharmacy/prescription?visitId=${v.id}&patientId=${v.patientId}',
                    ),
                    child: const Text(ArStrings.prescription),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
