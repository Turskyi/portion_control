import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/demo_calculator/demo_calculator_bloc.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_calculator_content.dart';
import 'package:portion_control/ui/widgets/blurred_app_bar.dart';
import 'package:portion_control/ui/widgets/gradient_background_scaffold.dart';
import 'package:portion_control/ui/widgets/leading_widget.dart';

class DemoCalculatorPage extends StatelessWidget {
  const DemoCalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DemoCalculatorBloc>(
      create: (BuildContext _) => DemoCalculatorBloc(),
      child: GradientBackgroundScaffold(
        appBar: BlurredAppBar(
          leading: kIsWeb ? const LeadingWidget() : null,
          title: translate('demo_calculator.title'),
        ),
        body: const DemoCalculatorContent(),
      ),
    );
  }
}
