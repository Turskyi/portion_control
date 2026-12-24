import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/demo_calculator/demo_calculator_bloc.dart';
import 'package:portion_control/domain/enums/midpoint_portion_control_action.dart';
import 'package:portion_control/domain/models/bmi_category.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_midpoint_diagram.dart';
import 'package:portion_control/ui/home/widgets/midpoint_shimmer_text.dart';

class DemoMidpointAnalysisCard extends StatelessWidget {
  const DemoMidpointAnalysisCard({super.key});

  @override
  Widget build(BuildContext context) {
    String t(String key, {Map<String, Object?>? args}) {
      return translate(key, args: args);
    }

    final ThemeData theme = Theme.of(context);

    final TextTheme textTheme = theme.textTheme;
    final String kgSuffix = translate('healthy_weight.kg_suffix');

    return BlocBuilder<DemoCalculatorBloc, DemoCalculatorState>(
      builder: (BuildContext context, DemoCalculatorState state) {
        if (state.hasValidInputs) {
          final (double minHealthy, double maxHealthy) =
              state.healthyWeightRange;
          final double midpoint = state.midpointWeight;
          final double diff = state.midpointDifference;
          final BmiCategory category = state.bmiCategory;
          final MidpointPortionControlAction action = state.portionAction;

          final String midpointText =
              '${translate('healthy_weight.midpoint_prefix')}'
              '${midpoint.toStringAsFixed(1)}$kgSuffix';

          final String distanceText = switch (diff) {
            > 0 => t(
              'demo_calculator.distance_above_midpoint',
              args: <String, Object?>{'difference': diff.toStringAsFixed(1)},
            ),
            < 0 => t(
              'demo_calculator.distance_below_midpoint',
              args: <String, Object?>{
                'difference': diff.abs().toStringAsFixed(1),
              },
            ),
            _ => t('demo_calculator.at_midpoint'),
          };

          final String strategyText = switch (action) {
            MidpointPortionControlAction.decrease => t(
              'demo_calculator.portion_strategy_decrease',
            ),
            MidpointPortionControlAction.increase => t(
              'demo_calculator.portion_strategy_increase',
            ),
            MidpointPortionControlAction.maintain => t(
              'demo_calculator.portion_strategy_maintain',
            ),
          };

          return Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: <Widget>[
                  Text(
                    t('demo_calculator.results_title'),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${translate('healthy_weight.range_prefix')}'
                    '${minHealthy.toStringAsFixed(1)}'
                    '${translate('healthy_weight.range_separator')}'
                    '${maxHealthy.toStringAsFixed(1)}$kgSuffix',
                    style: textTheme.titleMedium,
                  ),

                  Text(
                    category.message,
                    style: textTheme.titleMedium?.copyWith(
                      color: category.color(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${translate("healthy_weight.your_bmi_prefix")}'
                    '${BmiCategory.roundBmi(state.bmi)}',
                    style: textTheme.titleMedium,
                  ),

                  const Divider(),
                  if (!(state.bodyWeight > 0 &&
                      midpoint > 0 &&
                      minHealthy < maxHealthy))
                    MidpointShimmerText(
                      text: midpointText,
                      style: textTheme.titleMedium,
                      cycleDuration: const Duration(seconds: 10),
                      shimmerDuration: const Duration(milliseconds: 4400),
                    ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withOpacity(
                        0.3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: <Widget>[
                        Text(
                          distanceText,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (category != BmiCategory.healthy)
                          Text(
                            strategyText,
                            style: textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                  DemoMidpointDiagram(
                    currentWeight: state.bodyWeight,
                    midpointWeight: midpoint,
                    minHealthyWeight: minHealthy,
                    maxHealthyWeight: maxHealthy,
                  ),
                ],
              ),
            ),
          );
        } else {
          return Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                translate('demo_calculator.enter_inputs_instruction'),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
