import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../cubit/owners_list_cubit.dart';

class OwnersFilterChips extends StatelessWidget {
  const OwnersFilterChips({super.key, required this.value, required this.onChanged});

  final OwnerSpeciesFilter value;
  final ValueChanged<OwnerSpeciesFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: Row(
        children: [
          for (final entry in const [
            (OwnerSpeciesFilter.all, ArStrings.filterAll),
            (OwnerSpeciesFilter.cats, ArStrings.filterCats),
            (OwnerSpeciesFilter.dogs, ArStrings.filterDogs),
            (OwnerSpeciesFilter.horses, ArStrings.filterHorses),
          ]) ...[
            Padding(
              padding: EdgeInsetsDirectional.only(end: tokens.spacingS),
              child: FilterChip(
                label: Text(entry.$2),
                selected: value == entry.$1,
                onSelected: (_) => onChanged(entry.$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
