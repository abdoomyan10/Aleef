import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../visits/presentation/widgets/weight_chart.dart';

class PatientWeightTab extends StatelessWidget {
  const PatientWeightTab({super.key, required this.weights});

  final List<PatientWeight> weights;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final descending = [...weights]..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return ListView(
      padding: EdgeInsets.all(tokens.spacingL),
      children: [
        SoftCard(child: WeightChart(weights: weights)),
        SizedBox(height: tokens.spacingL),
        Text(ArStrings.tabWeight, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: tokens.spacingS),
        if (descending.isEmpty)
          const Text(ArStrings.emptyWeights)
        else
          for (final w in descending)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(ArStrings.weightKgLabel(w.weightGrams / 1000.0)),
              subtitle: Text(DateFormat('yyyy-MM-dd HH:mm').format(w.measuredAt.toLocal())),
            ),
      ],
    );
  }
}
