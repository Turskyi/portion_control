import 'package:flutter_test/flutter_test.dart';
import 'package:portion_control/application_services/blocs/demo_calculator/demo_calculator_bloc.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/models/bmi_category.dart';

void main() {
  group('DemoCalculatorBloc', () {
    late DemoCalculatorBloc bloc;

    setUp(() {
      bloc = DemoCalculatorBloc();
    });

    tearDown(() {
      bloc.close();
    });

    test('initial state has empty values', () {
      expect(bloc.state.heightInCm, 0.0);
      expect(bloc.state.bodyWeight, 0.0);
      expect(bloc.state.dateOfBirth, isNull);
      expect(bloc.state.gender, Gender.preferNotToSay);
      expect(bloc.state.hasValidInputs, false);
    });

    test(
      'calculates adult biometrics correctly when height and weight updated',
      () async {
        bloc.add(const UpdateDemoHeight('175'));
        bloc.add(const UpdateDemoBodyWeight('85'));

        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<DemoCalculatorState>((DemoCalculatorState state) {
              return state.heightInCm == 175.0 &&
                  state.bodyWeight == 85.0 &&
                  state.hasValidInputs &&
                  state.bmi > 0 &&
                  state.midpointWeight > 0 &&
                  state.midpointDifference > 0;
            }),
          ),
        );
      },
    );

    test('identifies minor status and pediatric calculations', () async {
      final DateTime minorDob = DateTime.now().subtract(
        const Duration(days: 365 * 15),
      );
      bloc.add(UpdateDemoDateOfBirth(minorDob));
      bloc.add(const UpdateDemoGender(Gender.male));
      bloc.add(const UpdateDemoHeight('160'));
      bloc.add(const UpdateDemoBodyWeight('50'));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<DemoCalculatorState>((DemoCalculatorState state) {
            return state.isMinor &&
                state.gender == Gender.male &&
                state.bmiCategory == BmiCategory.healthy;
          }),
        ),
      );
    });
  });
}
