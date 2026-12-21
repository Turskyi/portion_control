import 'package:flutter_test/flutter_test.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/models/bmi_category.dart';
import 'package:portion_control/domain/models/pediatric_bmi_tables.dart';

void main() {
  group('BmiCategory Adults', () {
    test(
      'Test Case 1 — Boundary above healthy range (critical regression test)',
      () {
        const double height = 171; // cm
        const double weight = 72.9; // kg

        final (double min, double max) = BmiCategory.healthyWeightRange(height);

        expect(min, 54.1);
        expect(max, 72.8);

        final BmiCategory category = BmiCategory.fromWeightAndHeight(
          weightKg: weight,
          heightCm: height,
        );

        expect(
          weight,
          greaterThan(max),
          reason: 'Weight should be above displayed healthy range',
        );
        expect(
          category,
          BmiCategory.overweight,
          reason:
              '72.9kg should be overweight for 171cm height if max healthy '
              'weight is 72.8kg',
        );
      },
    );

    test('Test Case 2 — Exact upper healthy boundary', () {
      const double height = 171; // cm
      const double weight = 72.8; // kg

      final (double min, double max) = BmiCategory.healthyWeightRange(height);

      expect(min, 54.1);
      expect(max, 72.8);

      final BmiCategory category = BmiCategory.fromWeightAndHeight(
        weightKg: weight,
        heightCm: height,
      );

      expect(weight, lessThanOrEqualTo(max));
      expect(category, BmiCategory.healthy);
    });

    test('Test Case 3 — Mid healthy value', () {
      const double height = 171; // cm
      const double weight = 65; // kg

      final BmiCategory category = BmiCategory.fromWeightAndHeight(
        weightKg: weight,
        heightCm: height,
      );

      expect(category, BmiCategory.healthy);
    });

    test('Test Case 4 - Rounding consistency for displayed BMI', () {
      const double height = 171;
      const double weight = 72.9;
      final double bmi = weight / ((height / 100) * (height / 100));

      expect(BmiCategory.roundBmi(bmi), 24.9);

      final BmiCategory category = BmiCategory.fromWeightAndHeight(
        weightKg: weight,
        heightCm: height,
      );
      expect(category, BmiCategory.overweight);
    });
  });

  group('BmiCategory Pediatric Support (Option 2)', () {
    test('Boy age 5 pediatric healthy weight range', () {
      const double height = 110; // cm -> 1.1 m
      const int age = 5;
      const Gender gender = Gender.male;

      final (double minBmi, double maxBmi)? limits =
          PediatricBmiTables.getHealthyBmiRange(
            ageInYears: age,
            gender: gender,
          );
      expect(limits, (13.8, 16.8));

      final (
        double minWeight,
        double maxWeight,
      ) = BmiCategory.healthyWeightRange(
        height,
        ageInYears: age,
        gender: gender,
      );

      // 13.8 * 1.21 = 16.698 -> 16.7
      // 16.8 * 1.21 = 20.328 -> 20.3
      expect(minWeight, 16.7);
      expect(maxWeight, 20.3);

      final BmiCategory categoryHealthy = BmiCategory.fromWeightAndHeight(
        weightKg: 18.0,
        heightCm: height,
        ageInYears: age,
        gender: gender,
      );
      expect(categoryHealthy, BmiCategory.healthy);
    });

    test('Girl age 10 pediatric healthy weight range', () {
      const double height = 138; // cm -> 1.38 m
      const int age = 10;
      const Gender gender = Gender.female;

      final (double minBmi, double maxBmi)? limits =
          PediatricBmiTables.getHealthyBmiRange(
            ageInYears: age,
            gender: gender,
          );
      expect(limits, (14.5, 20.0));

      final (
        double minWeight,
        double maxWeight,
      ) = BmiCategory.healthyWeightRange(
        height,
        ageInYears: age,
        gender: gender,
      );

      // 14.5 * 1.9044 = 27.61 -> 27.6
      // 20.0 * 1.9044 = 38.088 -> 38.1
      expect(minWeight, 27.6);
      expect(maxWeight, 38.1);
    });

    test(
      'Minor with non-binary/unspecified gender falls back to adult range',
      () {
        const double height = 150; // cm
        const int age = 12;
        const Gender gender = Gender.preferNotToSay;

        final (
          double minWeight,
          double maxWeight,
        ) = BmiCategory.healthyWeightRange(
          height,
          ageInYears: age,
          gender: gender,
        );

        // Falls back to adult 18.5 - 24.9
        // 18.5 * 2.25 = 41.6
        // 24.9 * 2.25 = 56.0
        expect(minWeight, 41.6);
        expect(maxWeight, 56.0);
      },
    );
  });
}
