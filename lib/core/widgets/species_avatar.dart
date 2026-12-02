import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Circular avatar hinting at patient species.
class SpeciesAvatar extends StatelessWidget {
  const SpeciesAvatar({super.key, this.speciesName, this.isEquine = false, this.size = 40});

  final String? speciesName;
  final bool isEquine;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.surfaceHigh,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.outline),
      ),
      alignment: Alignment.center,
      child: Icon(_icon, size: size * 0.5, color: tokens.primary),
    );
  }

  IconData get _icon {
    if (isEquine) return Icons.pets;
    final name = (speciesName ?? '').toLowerCase();
    if (name.contains('قط') || name.contains('cat')) return Icons.cruelty_free;
    if (name.contains('كلب') || name.contains('dog')) return Icons.pets;
    if (name.contains('طائر') || name.contains('bird')) return Icons.flutter_dash;
    if (name.contains('خيل') || name.contains('horse')) return Icons.pets;
    return Icons.pets_outlined;
  }
}
