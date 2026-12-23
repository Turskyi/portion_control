part of 'demo_calculator_bloc.dart';

abstract class DemoCalculatorEvent {
  const DemoCalculatorEvent();
}

class UpdateDemoHeight extends DemoCalculatorEvent {
  const UpdateDemoHeight(this.heightStr);
  final String heightStr;
}

class UpdateDemoBodyWeight extends DemoCalculatorEvent {
  const UpdateDemoBodyWeight(this.weightStr);
  final String weightStr;
}

class UpdateDemoDateOfBirth extends DemoCalculatorEvent {
  const UpdateDemoDateOfBirth(this.dateOfBirth);
  final DateTime? dateOfBirth;
}

class UpdateDemoGender extends DemoCalculatorEvent {
  const UpdateDemoGender(this.gender);
  final Gender gender;
}

class ResetDemoInputs extends DemoCalculatorEvent {
  const ResetDemoInputs();
}
