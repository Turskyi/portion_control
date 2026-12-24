import 'package:portion_control/domain/enums/gender.dart';

/// Provides CDC/WHO pediatric BMI 5th and 85th percentile threshold boundaries
/// for children and adolescents aged 2 to 19 years.
///
/// Under 5th percentile: Underweight
/// 5th to <85th percentile: Healthy Weight
/// 85th to <95th percentile: Overweight
/// >= 95th percentile: Obese
abstract final class PediatricBmiTables {
  const PediatricBmiTables._();

  // Boys 5th percentile (min healthy BMI) by age 2..19
  static const Map<int, double> _boysMinHealthyBmi = <int, double>{
    2: 14.7,
    3: 14.3,
    4: 14.0,
    5: 13.8,
    6: 13.8,
    7: 13.8,
    8: 14.0,
    9: 14.2,
    10: 14.5,
    11: 14.9,
    12: 15.3,
    13: 15.8,
    14: 16.3,
    15: 16.8,
    16: 17.3,
    17: 17.8,
    18: 18.2,
    19: 18.5,
  };

  // Boys 85th percentile (max healthy BMI) by age 2..19
  static const Map<int, double> _boysMaxHealthyBmi = <int, double>{
    2: 18.2,
    3: 17.4,
    4: 16.9,
    5: 16.8,
    6: 17.0,
    7: 17.4,
    8: 18.0,
    9: 18.6,
    10: 19.4,
    11: 20.2,
    12: 21.0,
    13: 21.8,
    14: 22.6,
    15: 23.4,
    16: 24.2,
    17: 24.9,
    18: 25.5,
    19: 26.0,
  };

  // Girls 5th percentile (min healthy BMI) by age 2..19
  static const Map<int, double> _girlsMinHealthyBmi = <int, double>{
    2: 14.4,
    3: 14.0,
    4: 13.7,
    5: 13.5,
    6: 13.5,
    7: 13.6,
    8: 13.8,
    9: 14.1,
    10: 14.5,
    11: 15.0,
    12: 15.5,
    13: 16.0,
    14: 16.5,
    15: 17.0,
    16: 17.4,
    17: 17.7,
    18: 17.9,
    19: 18.0,
  };

  // Girls 85th percentile (max healthy BMI) by age 2..19
  static const Map<int, double> _girlsMaxHealthyBmi = <int, double>{
    2: 18.0,
    3: 17.2,
    4: 16.8,
    5: 16.8,
    6: 17.1,
    7: 17.6,
    8: 18.3,
    9: 19.1,
    10: 20.0,
    11: 20.9,
    12: 21.7,
    13: 22.5,
    14: 23.3,
    15: 24.0,
    16: 24.6,
    17: 24.9,
    18: 25.2,
    19: 25.5,
  };

  /// Returns `(minHealthyBmi, maxHealthyBmi)` for the given [ageInYears]
  /// and [gender].
  ///
  /// Returns `null` if the age is outside 2..19 or if [gender] is not
  /// `male` or `female`.
  static (double minBmi, double maxBmi)? getHealthyBmiRange({
    required int ageInYears,
    required Gender gender,
  }) {
    if (ageInYears < 2 || ageInYears > 19) return null;

    final int clampedAge = ageInYears.clamp(2, 19);

    if (gender == Gender.male) {
      final double? minBmi = _boysMinHealthyBmi[clampedAge];
      final double? maxBmi = _boysMaxHealthyBmi[clampedAge];
      if (minBmi != null && maxBmi != null) {
        return (minBmi, maxBmi);
      }
    } else if (gender == Gender.female) {
      final double? minBmi = _girlsMinHealthyBmi[clampedAge];
      final double? maxBmi = _girlsMaxHealthyBmi[clampedAge];
      if (minBmi != null && maxBmi != null) {
        return (minBmi, maxBmi);
      }
    }

    return null;
  }
}
