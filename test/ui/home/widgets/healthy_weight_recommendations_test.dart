import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/home/widgets/healthy_weight_recommendations.dart';
import 'package:portion_control/ui/widgets/midpoint_diagram.dart';

import '../../../helpers/translate_test_helper.dart';

void main() {
  late LocalizationDelegate delegate;

  setUpAll(() async {
    delegate = await setUpFlutterTranslateForTests();
  });

  Widget buildTestableWidget({
    required double height,
    required double weight,
  }) {
    return LocalizedApp(
      delegate,
      MaterialApp(
        home: Scaffold(
          body: HealthyWeightRecommendations(
            height: height,
            weight: weight,
          ),
        ),
      ),
    );
  }

  group('HealthyWeightRecommendations Widget Tests', () {
    testWidgets(
      'renders MidpointDiagram when weight is positive and valid',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            height: 170.3,
            weight: 67.8,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(HealthyWeightRecommendations), findsOneWidget);
        expect(find.byType(MidpointDiagram), findsOneWidget);
      },
    );

    testWidgets(
      'hides MidpointDiagram when weight is 0',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            height: 170.3,
            weight: 0.0,
          ),
        );
        await tester.pump();

        expect(find.byType(HealthyWeightRecommendations), findsOneWidget);
        expect(find.byType(MidpointDiagram), findsNothing);
      },
    );
  });
}
