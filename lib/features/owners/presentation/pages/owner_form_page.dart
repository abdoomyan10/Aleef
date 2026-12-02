import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/request_status.dart';
import '../../domain/repositories/owners_repository.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../../domain/usecases/save_owner_usecase.dart';
import '../cubit/owner_form_cubit.dart';

class OwnerFormPage extends StatelessWidget {
  const OwnerFormPage({super.key, this.ownerId});

  final int? ownerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OwnerFormCubit(getOwner: getIt<GetOwnerUseCase>(), saveOwner: getIt<SaveOwnerUseCase>())
            ..load(ownerId),
      child: _OwnerFormView(ownerId: ownerId),
    );
  }
}

class _OwnerFormView extends StatefulWidget {
  const _OwnerFormView({required this.ownerId});
  final int? ownerId;

  @override
  State<_OwnerFormView> createState() => _OwnerFormViewState();
}

class _OwnerFormViewState extends State<_OwnerFormView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _phoneAlt = TextEditingController();
  final _notes = TextEditingController();
  bool _hydrated = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _phoneAlt.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _hydrate(OwnerFormState state) {
    if (_hydrated || state.owner == null) return;
    _hydrated = true;
    _name.text = state.owner!.name;
    _phone.text = state.owner!.phone ?? '';
    _phoneAlt.text = state.owner!.phoneAlt ?? '';
    _notes.text = state.owner!.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.ownerId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? ArStrings.editOwner : ArStrings.addOwner)),
      body: BlocConsumer<OwnerFormCubit, OwnerFormState>(
        listener: (context, state) {
          if (state.saveStatus.isSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text(ArStrings.successSaved)));
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          if (state.loadStatus.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          _hydrate(state);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: ArStrings.name),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? ArStrings.requiredField : null,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: ArStrings.phone),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _phoneAlt,
                  decoration: const InputDecoration(labelText: ArStrings.phoneAlt),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppTheme.spacingM),
                TextFormField(
                  controller: _notes,
                  decoration: const InputDecoration(labelText: ArStrings.notes),
                  maxLines: 3,
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    state.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppTheme.spacingXL),
                ElevatedButton(
                  onPressed: state.saveStatus.isLoading
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) return;
                          context.read<OwnerFormCubit>().save(
                            SaveOwnerParams(
                              id: widget.ownerId,
                              name: _name.text,
                              phone: _phone.text,
                              phoneAlt: _phoneAlt.text,
                              notes: _notes.text,
                            ),
                          );
                        },
                  child: state.saveStatus.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(ArStrings.save),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
