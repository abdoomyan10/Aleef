import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/quantity.dart';
import '../../domain/dose_calculator.dart';

class DoseCalculatorState extends Equatable {
  const DoseCalculatorState({this.result, this.errorMessage});

  final Quantity? result;
  final String? errorMessage;

  DoseCalculatorState copyWith({Quantity? result, String? errorMessage, bool clearResult = false}) {
    return DoseCalculatorState(
      result: clearResult ? null : (result ?? this.result),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [result, errorMessage];
}

class DoseCalculatorCubit extends Cubit<DoseCalculatorState> {
  DoseCalculatorCubit() : super(const DoseCalculatorState());

  void calculate({
    required double weightKg,
    required double doseMgPerKg,
    required double concentrationMgPerMl,
  }) {
    try {
      final qty = DoseCalculator.volumeMl(
        weightKg: weightKg,
        doseMgPerKg: doseMgPerKg,
        concentrationMgPerMl: concentrationMgPerMl,
      );
      emit(DoseCalculatorState(result: qty));
    } catch (e) {
      emit(DoseCalculatorState(errorMessage: e.toString()));
    }
  }

  void clear() => emit(const DoseCalculatorState());
}
