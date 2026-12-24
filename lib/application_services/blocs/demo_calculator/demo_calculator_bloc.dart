import 'package:bloc/bloc.dart';
import 'package:portion_control/application_services/interactors/calculate_portion_control_use_case.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/enums/midpoint_portion_control_action.dart';
import 'package:portion_control/domain/models/bmi_category.dart';
import 'package:portion_control/res/constants/constants.dart' as constants;

part 'demo_calculator_event.dart';
part 'demo_calculator_state.dart';

class DemoCalculatorBloc
    extends Bloc<DemoCalculatorEvent, DemoCalculatorState> {
  DemoCalculatorBloc() : super(const DemoCalculatorState()) {
    on<UpdateDemoHeight>(_onUpdateHeight);
    on<UpdateDemoBodyWeight>(_onUpdateBodyWeight);
    on<UpdateDemoDateOfBirth>(_onUpdateDateOfBirth);
    on<UpdateDemoGender>(_onUpdateGender);
    on<ResetDemoInputs>(_onResetInputs);
  }

  void _onUpdateHeight(
    UpdateDemoHeight event,
    Emitter<DemoCalculatorState> emit,
  ) {
    final double? height = double.tryParse(event.heightStr);
    emit(state.copyWith(heightInCm: height ?? 0.0));
  }

  void _onUpdateBodyWeight(
    UpdateDemoBodyWeight event,
    Emitter<DemoCalculatorState> emit,
  ) {
    final double? weight = double.tryParse(event.weightStr);
    emit(state.copyWith(bodyWeight: weight ?? 0.0));
  }

  void _onUpdateDateOfBirth(
    UpdateDemoDateOfBirth event,
    Emitter<DemoCalculatorState> emit,
  ) {
    emit(state.copyWith(dateOfBirth: event.dateOfBirth));
  }

  void _onUpdateGender(
    UpdateDemoGender event,
    Emitter<DemoCalculatorState> emit,
  ) {
    emit(state.copyWith(gender: event.gender));
  }

  void _onResetInputs(
    ResetDemoInputs event,
    Emitter<DemoCalculatorState> emit,
  ) {
    emit(const DemoCalculatorState());
  }
}
