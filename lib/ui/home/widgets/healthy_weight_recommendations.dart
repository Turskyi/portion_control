import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/models/bmi_category.dart';
import 'package:portion_control/ui/home/widgets/midpoint_shimmer_text.dart';
import 'package:portion_control/ui/widgets/midpoint_diagram.dart';
import 'package:url_launcher/url_launcher.dart';

class HealthyWeightRecommendations extends StatelessWidget {
  const HealthyWeightRecommendations({
    required this.height,
    required this.weight,
    this.ageInYears,
    this.gender,
    super.key,
  });

  /// in cm.
  final double height;

  /// in kg
  final double weight;

  final int? ageInYears;
  final Gender? gender;

  @override
  Widget build(BuildContext context) {
    // Calculate Body Mass Index (BMI).
    final double heightInMeters = height / 100;
    final double bmi = weight / (heightInMeters * heightInMeters);

    // Calculate healthy weight range.
    final (
      double minHealthyWeight,
      double maxHealthyWeight,
    ) = BmiCategory.healthyWeightRange(
      height,
      ageInYears: ageInYears,
      gender: gender,
    );
    final double midpointWeight = BmiCategory.midpointWeight(
      height,
      ageInYears: ageInYears,
      gender: gender,
    );

    final TextTheme textTheme = Theme.of(context).textTheme;
    final String kgSuffix = translate('healthy_weight.kg_suffix');

    final String midpointText =
        '${translate('healthy_weight.midpoint_prefix')}'
        '${midpointWeight.toStringAsFixed(1)}$kgSuffix';

    final BmiCategory category = BmiCategory.fromWeightAndHeight(
      weightKg: weight,
      heightCm: height,
      ageInYears: ageInYears,
      gender: gender,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${translate("healthy_weight.your_bmi_prefix")}'
                          '${BmiCategory.roundBmi(bmi)}',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        tooltip: translate(
                          'healthy_weight.bmi_info_button_tooltip',
                        ),
                        onPressed: () {
                          _showBmiSourcesDialog(context);
                        },
                      ),
                    ],
                  ),
                  Text(
                    '${translate('healthy_weight.range_prefix')}'
                    '${minHealthyWeight.toStringAsFixed(1)}'
                    '${translate('healthy_weight.range_separator')}'
                    '${maxHealthyWeight.toStringAsFixed(1)}$kgSuffix',
                    style: textTheme.titleMedium,
                  ),
                  if (!(weight > 0 &&
                      midpointWeight > 0 &&
                      minHealthyWeight < maxHealthyWeight))
                    MidpointShimmerText(
                      text: midpointText,
                      style: textTheme.titleMedium,
                      cycleDuration: const Duration(seconds: 10),
                      shimmerDuration: const Duration(milliseconds: 4400),
                    ),
                  Text(
                    category.message,
                    style: textTheme.titleLarge?.copyWith(
                      color: category.color(context),
                    ),
                  ),
                  if (weight > 0 &&
                      midpointWeight > 0 &&
                      minHealthyWeight < maxHealthyWeight)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: MidpointDiagram(
                        currentWeight: weight,
                        midpointWeight: midpointWeight,
                        minHealthyWeight: minHealthyWeight,
                        maxHealthyWeight: maxHealthyWeight,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showBmiSourcesDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            translate('healthy_weight.bmi_sources_title'),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Text(
                    translate('app.medical_disclaimer_full'),
                  ),
                ),
                Text(
                  translate(
                    'healthy_weight.bmi_sources_description',
                  ),
                ),
                TextButton(
                  onPressed: _launchWhoUrl,
                  child: Text(translate('healthy_weight.bmi_source_who')),
                ),
                TextButton(
                  onPressed: _launchCdcUrl,
                  child: Text(
                    translate('healthy_weight.bmi_source_cdc'),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                MaterialLocalizations.of(
                  context,
                ).closeButtonLabel,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _launchCdcUrl() {
    return launchUrl(
      Uri.parse(
        translate('healthy_weight.bmi_source_cdc_url'),
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<bool> _launchWhoUrl() {
    return launchUrl(
      Uri.parse(
        translate(
          'healthy_weight.bmi_source_who_url',
        ),
      ),
      mode: LaunchMode.externalApplication,
    );
  }
}
