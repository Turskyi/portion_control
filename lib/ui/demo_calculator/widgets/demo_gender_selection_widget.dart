import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/demo_calculator/demo_calculator_bloc.dart';
import 'package:portion_control/domain/enums/gender.dart';

class DemoGenderSelectionWidget extends StatelessWidget {
  const DemoGenderSelectionWidget({
    required this.gender,
    required this.isMinor,
    super.key,
  });

  final Gender gender;
  final bool isMinor;

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final TextTheme textTheme = themeData.textTheme;
    final Color dividerColor = themeData.dividerColor;
    final TextStyle? titleMedium = textTheme.titleMedium;

    final List<Gender> availableGenders = isMinor
        ? <Gender>[Gender.male, Gender.female]
        : Gender.values;

    final Gender? dropdownValue = isMinor && !gender.isMaleOrFemale
        ? null
        : gender;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: DropdownButtonFormField<Gender>(
        value: dropdownValue,
        decoration: InputDecoration(
          labelText: translate('gender'),
          filled: true,
          fillColor: themeData.colorScheme.secondary.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: dividerColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: themeData.primaryColor),
          ),
        ),
        items: availableGenders
            .map(
              (Gender g) => DropdownMenuItem<Gender>(
                value: g,
                child: Row(
                  children: <Widget>[
                    Text(
                      g.emoji,
                      style: TextStyle(fontSize: titleMedium?.fontSize),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      g.displayName,
                      style: TextStyle(
                        fontSize: titleMedium?.fontSize,
                        fontWeight: FontWeight.w600,
                        color: textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
        onChanged: (Gender? value) {
          if (value != null) {
            context.read<DemoCalculatorBloc>().add(UpdateDemoGender(value));
          }
        },
      ),
    );
  }
}
