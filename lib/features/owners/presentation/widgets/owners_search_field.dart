import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';

class OwnersSearchField extends StatelessWidget {
  const OwnersSearchField({super.key, required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacingL,
        tokens.spacingM,
        tokens.spacingL,
        tokens.spacingS,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: ArStrings.searchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: tokens.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            borderSide: BorderSide(color: tokens.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            borderSide: BorderSide(color: tokens.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            borderSide: BorderSide(color: tokens.primary, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: tokens.spacingL,
            vertical: tokens.spacingM,
          ),
        ),
      ),
    );
  }
}
