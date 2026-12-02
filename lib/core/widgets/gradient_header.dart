import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

enum GradientHeaderStyle { hero, primary }

/// Full-bleed gradient header for screen titles.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.style = GradientHeaderStyle.hero,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final GradientHeaderStyle style;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final gradient = style == GradientHeaderStyle.hero
        ? tokens.heroGradient
        : tokens.primaryGradient;
    final onGradient = tokens.onPrimary;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(gradient: gradient),
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacingL,
        tokens.spacingXXL,
        tokens.spacingL,
        tokens.spacingL,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (leading != null) ...[
                  IconTheme(
                    data: IconThemeData(color: onGradient),
                    child: leading!,
                  ),
                  SizedBox(width: tokens.spacingS),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: onGradient),
                  ),
                ),
                ...actions.map(
                  (a) => IconTheme(
                    data: IconThemeData(color: onGradient),
                    child: a,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              SizedBox(height: tokens.spacingS),
              Text(
                subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: onGradient.withValues(alpha: 0.9)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
