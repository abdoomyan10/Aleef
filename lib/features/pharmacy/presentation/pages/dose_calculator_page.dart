import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/dose_calculator_cubit.dart';

class DoseCalculatorPage extends StatelessWidget {
  const DoseCalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => DoseCalculatorCubit(), child: const _DoseCalculatorView());
  }
}

class _DoseCalculatorView extends StatefulWidget {
  const _DoseCalculatorView();

  @override
  State<_DoseCalculatorView> createState() => _DoseCalculatorViewState();
}

class _DoseCalculatorViewState extends State<_DoseCalculatorView> {
  final _weight = TextEditingController();
  final _dose = TextEditingController();
  final _concentration = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    _dose.dispose();
    _concentration.dispose();
    super.dispose();
  }

  void _calc() {
    final w = double.tryParse(_weight.text.trim().replaceAll(',', '.'));
    final d = double.tryParse(_dose.text.trim().replaceAll(',', '.'));
    final c = double.tryParse(_concentration.text.trim().replaceAll(',', '.'));
    if (w == null || d == null || c == null) return;
    context.read<DoseCalculatorCubit>().calculate(
      weightKg: w,
      doseMgPerKg: d,
      concentrationMgPerMl: c,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ArStrings.doseCalculator)),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        children: [
          Text(
            ArStrings.doseDisclaimer,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppTheme.spacingL),
          TextField(
            controller: _weight,
            decoration: const InputDecoration(labelText: ArStrings.weightKg),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: AppTheme.spacingM),
          TextField(
            controller: _dose,
            decoration: const InputDecoration(labelText: ArStrings.doseMgPerKg),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: AppTheme.spacingM),
          TextField(
            controller: _concentration,
            decoration: const InputDecoration(labelText: ArStrings.concentration),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: AppTheme.spacingL),
          ElevatedButton(onPressed: _calc, child: const Text(ArStrings.doseCalculator)),
          const SizedBox(height: AppTheme.spacingL),
          BlocBuilder<DoseCalculatorCubit, DoseCalculatorState>(
            builder: (context, state) {
              if (state.errorMessage != null) {
                return Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                );
              }
              if (state.result != null) {
                return Text(
                  '${ArStrings.calculatedVolumeMl}: ${state.result!.format()}',
                  style: Theme.of(context).textTheme.titleMedium,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
