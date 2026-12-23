part of 'demo_calculator_bloc.dart';

class DemoCalculatorState {
  const DemoCalculatorState({
    this.heightInCm = 0.0,
    this.bodyWeight = 0.0,
    this.dateOfBirth,
    this.gender = Gender.preferNotToSay,
  });

  final double heightInCm;
  final double bodyWeight;
  final DateTime? dateOfBirth;
  final Gender gender;

  int get age {
    if (dateOfBirth == null) return 0;
    final DateTime now = DateTime.now();
    final int year = dateOfBirth!.year;
    final int month = dateOfBirth!.month;
    final int day = dateOfBirth!.day;
    int calculatedAge = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      calculatedAge--;
    }
    return calculatedAge;
  }

  bool get isMinor => dateOfBirth != null && age < 20;

  bool get hasValidInputs =>
      heightInCm >= constants.kMinUserHeight && bodyWeight > 0;

  double get bmi {
    if (!hasValidInputs) return 0.0;
    final double heightInMeters = heightInCm / 100;
    return bodyWeight / (heightInMeters * heightInMeters);
  }

  (double min, double max) get healthyWeightRange {
    if (!hasValidInputs) return (0.0, 0.0);
    return BmiCategory.healthyWeightRange(
      heightInCm,
      ageInYears: dateOfBirth != null ? age : null,
      gender: gender,
    );
  }

  double get midpointWeight {
    if (!hasValidInputs) return 0.0;
    return BmiCategory.midpointWeight(
      heightInCm,
      ageInYears: dateOfBirth != null ? age : null,
      gender: gender,
    );
  }

  BmiCategory get bmiCategory {
    if (!hasValidInputs) return BmiCategory.healthy;
    return BmiCategory.fromWeightAndHeight(
      weightKg: bodyWeight,
      heightCm: heightInCm,
      ageInYears: dateOfBirth != null ? age : null,
      gender: gender,
    );
  }

  double get midpointDifference {
    if (!hasValidInputs) return 0.0;
    final double diff = bodyWeight - midpointWeight;
    return (diff * 10).roundToDouble() / 10;
  }

  MidpointPortionControlAction get portionAction {
    if (!hasValidInputs) return MidpointPortionControlAction.maintain;
    return CalculatePortionControlUseCase.resolveMidpointPortionControlAction(
      bodyWeight: bodyWeight,
      midpointWeight: midpointWeight,
      buffer: constants.kMidpointBuffer,
    );
  }

  DemoCalculatorState copyWith({
    double? heightInCm,
    double? bodyWeight,
    Object? dateOfBirth = _sentinel,
    Gender? gender,
  }) {
    return DemoCalculatorState(
      heightInCm: heightInCm ?? this.heightInCm,
      bodyWeight: bodyWeight ?? this.bodyWeight,
      dateOfBirth: dateOfBirth == _sentinel
          ? this.dateOfBirth
          : dateOfBirth as DateTime?,
      gender: gender ?? this.gender,
    );
  }
}

const Object _sentinel = Object();
