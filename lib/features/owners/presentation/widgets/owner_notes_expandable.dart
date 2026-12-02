import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';

class OwnerNotesExpandable extends StatefulWidget {
  const OwnerNotesExpandable({super.key, required this.notes, required this.onGradient});

  final String notes;
  final Color onGradient;

  @override
  State<OwnerNotesExpandable> createState() => _OwnerNotesExpandableState();
}

class _OwnerNotesExpandableState extends State<OwnerNotesExpandable> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.notes,
          maxLines: _expanded ? null : 2,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: widget.onGradient.withValues(alpha: 0.9)),
        ),
        if (widget.notes.length > 80)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(
              foregroundColor: widget.onGradient,
              padding: EdgeInsets.symmetric(horizontal: tokens.spacingS),
            ),
            child: Text(_expanded ? ArStrings.notesCollapse : ArStrings.notesExpand),
          ),
      ],
    );
  }
}
