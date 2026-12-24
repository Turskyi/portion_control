import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/home/widgets/growth_chart_data_table.dart';

class UserDetailsInfoDialog extends StatelessWidget {
  const UserDetailsInfoDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => const UserDetailsInfoDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: RadialGradient(
            radius: 1.5,
            colors: <Color>[
              colorScheme.background,
              colorScheme.secondary,
            ],
            stops: const <double>[0.2, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: <Widget>[
              Text(
                translate('healthy_weight.user_details_info_title'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: <Widget>[
                      Text(
                        translate(
                          'healthy_weight.user_details_info_description',
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          title: Text(
                            translate(
                              'healthy_weight.growth_chart_expansion_title',
                            ),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          children: const <Widget>[
                            GrowthChartDataTable(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: Navigator.of(context).pop,
                  child: Text(
                    MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
