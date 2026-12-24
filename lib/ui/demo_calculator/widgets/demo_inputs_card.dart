import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/demo_calculator/demo_calculator_bloc.dart';
import 'package:portion_control/extensions/date_time_extension.dart';
import 'package:portion_control/res/constants/date_constants.dart'
    as date_constants;
import 'package:portion_control/ui/demo_calculator/widgets/demo_gender_selection_widget.dart';
import 'package:portion_control/ui/home/widgets/user_details_info_dialog.dart';
import 'package:portion_control/ui/widgets/input_row.dart';

class DemoInputsCard extends StatefulWidget {
  const DemoInputsCard({super.key});

  @override
  State<DemoInputsCard> createState() => _DemoInputsCardState();
}

class _DemoInputsCardState extends State<DemoInputsCard> {
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    String t(String key) => translate(key);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<DemoCalculatorBloc, DemoCalculatorState>(
      builder: (BuildContext context, DemoCalculatorState state) {
        final String dateOfBirthStr = state.dateOfBirth?.toReadableDate() ?? '';

        return Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        t('demo_calculator.inputs_title'),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      tooltip: t('healthy_weight.user_details_info_tooltip'),
                      onPressed: () {
                        UserDetailsInfoDialog.show(context);
                      },
                    ),
                  ],
                ),
                InputRow(
                  label: t('user_details_widget.label_date_of_birth'),
                  value: null,
                  controller: _dobController..text = dateOfBirthStr,
                  readOnly: true,
                  onTap: () => _pickDate(state.dateOfBirth),
                ),
                if (state.isMinor)
                  DemoGenderSelectionWidget(
                    gender: state.gender,
                    isMinor: state.isMinor,
                  ),
                InputRow(
                  label: t('user_details_widget.label_height'),
                  value: null,
                  unit: t('user_details_widget.unit_cm'),
                  isRequired: true,
                  controller: _heightController,
                  onChanged: (String value) {
                    context.read<DemoCalculatorBloc>().add(
                      UpdateDemoHeight(value),
                    );
                  },
                ),
                InputRow(
                  label: t('home_page.body_weight_label'),
                  value: null,
                  unit: t('home_page.kg_unit'),
                  isRequired: true,
                  controller: _weightController,
                  onChanged: (String value) {
                    context.read<DemoCalculatorBloc>().add(
                      UpdateDemoBodyWeight(value),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _dobController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime? currentDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? DateTime(1995, 1, 1),
      firstDate: date_constants.kMaxAllowedBirthDate,
      lastDate: date_constants.kMinAllowedBirthDate,
    );

    if (mounted && picked != null) {
      context.read<DemoCalculatorBloc>().add(UpdateDemoDateOfBirth(picked));
    }
  }
}
