import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/models/pediatric_bmi_tables.dart';

enum BmiCategory {
  underweight,
  healthy,
  overweight,
  obese;

  static const double minHealthyBmi = 18.5;
  static const double maxHealthyBmi = 24.9;

  /// Determines the [BmiCategory] for a given [bmi], optionally considering
  /// pediatric age (2..17) and biological [gender].
  static BmiCategory fromBmi(
    double bmi, {
    int? ageInYears,
    Gender? gender,
  }) {
    final double roundedBmi = roundBmi(bmi);
    final (double minBmi, double maxBmi) = getHealthyBmiLimits(
      ageInYears: ageInYears,
      gender: gender,
    );

    if (roundedBmi < minBmi) {
      return BmiCategory.underweight;
    } else if (roundedBmi <= maxBmi) {
      return BmiCategory.healthy;
    } else if (roundedBmi < (maxBmi + 5.1)) {
      return BmiCategory.overweight;
    } else {
      return BmiCategory.obese;
    }
  }

  /// Calculates the classification based on weight and height to ensure
  /// consistency with the displayed healthy weight range.
  static BmiCategory fromWeightAndHeight({
    required double weightKg,
    required double heightCm,
    int? ageInYears,
    Gender? gender,
  }) {
    final (
      double minHealthyWeight,
      double maxHealthyWeight,
    ) = healthyWeightRange(
      heightCm,
      ageInYears: ageInYears,
      gender: gender,
    );

    // Round weight to 1 decimal place to match UI input and display.
    final double roundedWeight = (weightKg * 10).roundToDouble() / 10;

    if (roundedWeight < minHealthyWeight) {
      return BmiCategory.underweight;
    } else if (roundedWeight <= maxHealthyWeight) {
      return BmiCategory.healthy;
    } else {
      final double heightInMeters = heightCm / 100;
      final double bmi = weightKg / (heightInMeters * heightInMeters);
      final double roundedBmi = roundBmi(bmi);

      final (double _, double maxHealthyBmi) = getHealthyBmiLimits(
        ageInYears: ageInYears,
        gender: gender,
      );
      final double obeseThreshold = maxHealthyBmi + 5.1;

      if (roundedBmi < obeseThreshold) {
        return BmiCategory.overweight;
      } else {
        return BmiCategory.obese;
      }
    }
  }

  /// Returns `(minHealthyBmi, maxHealthyBmi)` for standard adults or
  /// pediatric ages.
  static (double min, double max) getHealthyBmiLimits({
    int? ageInYears,
    Gender? gender,
  }) {
    if (ageInYears != null &&
        gender != null &&
        ageInYears >= 2 &&
        ageInYears <= 17 &&
        gender.isMaleOrFemale) {
      final (double minBmi, double maxBmi)? pediatricLimits =
          PediatricBmiTables.getHealthyBmiRange(
            ageInYears: ageInYears,
            gender: gender,
          );
      if (pediatricLimits != null) {
        return pediatricLimits;
      }
    }

    return (minHealthyBmi, maxHealthyBmi);
  }

  /// Returns the healthy weight range (min, max) for a given height in cm,
  /// rounded to 1 decimal place.
  static (double min, double max) healthyWeightRange(
    double heightCm, {
    int? ageInYears,
    Gender? gender,
  }) {
    final double heightInMeters = heightCm / 100;
    final double h2 = heightInMeters * heightInMeters;

    final (double minBmi, double maxBmi) = getHealthyBmiLimits(
      ageInYears: ageInYears,
      gender: gender,
    );

    return (
      (minBmi * h2 * 10).roundToDouble() / 10,
      (maxBmi * h2 * 10).roundToDouble() / 10,
    );
  }

  /// Returns midpoint of healthy weight range for a given height in cm,
  /// rounded to 1 decimal place.
  static double midpointWeight(
    double heightCm, {
    int? ageInYears,
    Gender? gender,
  }) {
    final (
      double minHealthyWeight,
      double maxHealthyWeight,
    ) = healthyWeightRange(
      heightCm,
      ageInYears: ageInYears,
      gender: gender,
    );
    return ((minHealthyWeight + maxHealthyWeight) / 2 * 10).roundToDouble() /
        10;
  }

  static double roundBmi(double bmi) {
    // Round to 1 decimal place to match the displayed value and standard
    // thresholds.
    return (bmi * 10).roundToDouble() / 10;
  }

  String get message => translate('healthy_weight.${name}_message');

  Color color(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return switch (this) {
      BmiCategory.underweight => colorScheme.primaryContainer,
      BmiCategory.healthy => colorScheme.tertiary,
      BmiCategory.overweight => colorScheme.secondaryContainer,
      BmiCategory.obese => colorScheme.error,
    };
  }
}
