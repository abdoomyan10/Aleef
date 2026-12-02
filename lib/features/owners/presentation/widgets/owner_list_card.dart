import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/highlight_text.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../cubit/owners_list_cubit.dart';

class OwnerListCard extends StatelessWidget {
  const OwnerListCard({super.key, required this.vm, this.query = '', this.onTap});

  final OwnerListVm vm;
  final String query;
  final VoidCallback? onTap;

  static Color initialColor(AppTokens tokens, String name) {
    final palette = [tokens.primary, tokens.cyan, tokens.deep, tokens.warm, tokens.primaryLight];
    final hash = name.codeUnits.fold<int>(0, (a, b) => a + b);
    return palette[hash.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final owner = vm.owner;
    final initial = owner.name.trim().isEmpty
        ? '?'
        : String.fromCharCode(owner.name.trim().runes.first);
    final color = initialColor(tokens, owner.name);
    final base = Theme.of(context).textTheme.titleMedium!;
    final highlight = base.copyWith(color: tokens.primary, fontWeight: FontWeight.w700);
    final phoneStyle = Theme.of(context).textTheme.bodySmall!.copyWith(color: tokens.textSecondary);

    return SoftCard(
      onTap: onTap,
      margin: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spacingL,
        vertical: tokens.spacingS,
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
            child: Text(
              initial,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
            ),
          ),
          SizedBox(width: tokens.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  highlightQuery(
                    text: owner.name,
                    query: query,
                    baseStyle: base,
                    highlightStyle: highlight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: tokens.spacingXS),
                Text.rich(
                  highlightQuery(
                    text: owner.phone ?? '—',
                    query: query,
                    baseStyle: phoneStyle,
                    highlightStyle: phoneStyle.copyWith(
                      color: tokens.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (vm.patients.isNotEmpty) ...[
                  SizedBox(height: tokens.spacingS),
                  _PatientAvatarsRow(patients: vm.patients),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientAvatarsRow extends StatelessWidget {
  const _PatientAvatarsRow({required this.patients});

  final List<PatientSummaryVm> patients;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final show = patients.take(4).toList();
    final extra = patients.length - show.length;
    return SizedBox(
      height: 28,
      child: Stack(
        children: [
          for (var i = 0; i < show.length; i++)
            PositionedDirectional(
              start: i * 18.0,
              child: SpeciesAvatar(
                speciesName: show[i].speciesName,
                isEquine: show[i].isEquine,
                size: 28,
              ),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: show.length * 18.0,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.surfaceHigh,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.outline),
                ),
                child: Text('+$extra', style: Theme.of(context).textTheme.labelSmall),
              ),
            ),
        ],
      ),
    );
  }
}
