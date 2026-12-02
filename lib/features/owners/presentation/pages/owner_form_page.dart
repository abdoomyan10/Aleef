import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/request_status.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/repositories/owners_repository.dart';
import '../../domain/usecases/get_owner_usecase.dart';
import '../../domain/usecases/list_owners_usecase.dart';
import '../../domain/usecases/save_owner_usecase.dart';
import '../cubit/owner_form_cubit.dart';

class OwnerFormPage extends StatelessWidget {
  const OwnerFormPage({super.key, this.ownerId});

  final int? ownerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnerFormCubit(
        getOwner: getIt<GetOwnerUseCase>(),
        saveOwner: getIt<SaveOwnerUseCase>(),
        listOwners: getIt<ListOwnersUseCase>(),
      )..load(ownerId),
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
  var _hydrated = false;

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
    final tokens = context.tokens;
    final isEdit = widget.ownerId != null;
    return Scaffold(
      backgroundColor: tokens.background,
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
            return Padding(
              padding: EdgeInsets.all(tokens.spacingL),
              child: Column(
                children: [
                  SkeletonBox(height: 56, borderRadius: tokens.radiusField),
                  SizedBox(height: tokens.spacingM),
                  SkeletonBox(height: 56, borderRadius: tokens.radiusField),
                ],
              ),
            );
          }
          _hydrate(state);
          return Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.all(tokens.spacingL),
                    children: [
                      AppTextField(
                        controller: _name,
                        label: ArStrings.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (v) => context.read<OwnerFormCubit>().validateName(v),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? ArStrings.requiredField : null,
                      ),
                      SizedBox(height: tokens.spacingM),
                      AppTextField(
                        controller: _phone,
                        label: ArStrings.phone,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d+\s\-]'))],
                        textInputAction: TextInputAction.next,
                        onChanged: (v) => context.read<OwnerFormCubit>().checkDuplicatePhone(
                          v,
                          excludeId: widget.ownerId,
                        ),
                      ),
                      if (state.duplicateOwnerName != null) ...[
                        SizedBox(height: tokens.spacingS),
                        Text(
                          ArStrings.duplicatePhoneNamed(state.duplicateOwnerName!),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: tokens.warm),
                        ),
                      ],
                      SizedBox(height: tokens.spacingM),
                      AppTextField(
                        controller: _phoneAlt,
                        label: ArStrings.phoneAlt,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d+\s\-]'))],
                        textInputAction: TextInputAction.next,
                      ),
                      SizedBox(height: tokens.spacingM),
                      AppTextField(
                        controller: _notes,
                        label: ArStrings.notes,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                      ),
                      if (state.errorMessage != null) ...[
                        SizedBox(height: tokens.spacingM),
                        Text(state.errorMessage!, style: TextStyle(color: tokens.error)),
                      ],
                      SizedBox(height: tokens.spacingXXXL),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.spacingL,
                    tokens.spacingS,
                    tokens.spacingL,
                    tokens.spacingL,
                  ),
                  child: GradientButton(
                    label: ArStrings.save,
                    isLoading: state.saveStatus.isLoading,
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
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
