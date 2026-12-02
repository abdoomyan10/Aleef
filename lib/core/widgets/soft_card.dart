import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Surface card with optional soft shadow (avoid elevated in long lists).
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.elevated = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final content = Padding(padding: padding ?? EdgeInsets.all(tokens.spacingL), child: child);

    return Container(
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        boxShadow: elevated ? tokens.softShadow : null,
        border: elevated ? null : Border.all(color: tokens.outline.withValues(alpha: 0.5)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(tokens.radiusCard),
                child: content,
              ),
      ),
    );
  }
}
