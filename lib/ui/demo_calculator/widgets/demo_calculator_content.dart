import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_disclaimer_card.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_inputs_card.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_midpoint_analysis_card.dart';
import 'package:portion_control/ui/widgets/responsive_content.dart';

class DemoCalculatorContent extends StatelessWidget {
  const DemoCalculatorContent({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double topPadding =
        MediaQuery.paddingOf(context).top + kToolbarHeight;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.0, topPadding, 16.0, 32.0),
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16.0,
          children: <Widget>[
            Text(
              translate('demo_calculator.description'),
              style: textTheme.bodyLarge,
            ),
            const DemoInputsCard(),
            const DemoMidpointAnalysisCard(),
            const DemoDisclaimerCard(),
          ],
        ),
      ),
    );
  }
}
