import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_midpoint_diagram.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_midpoint_diagram_painter.dart';

import '../../../helpers/translate_test_helper.dart';

void main() {
  late LocalizationDelegate delegate;

  setUpAll(() async {
    delegate = await setUpFlutterTranslateForTests();
  });

  Widget buildTestableWidget({
    required double currentWeight,
    required double midpointWeight,
    required double minHealthyWeight,
    required double maxHealthyWeight,
  }) {
    return LocalizedApp(
      delegate,
      MaterialApp(
        home: Scaffold(
          body: DemoMidpointDiagram(
            currentWeight: currentWeight,
            midpointWeight: midpointWeight,
            minHealthyWeight: minHealthyWeight,
            maxHealthyWeight: maxHealthyWeight,
          ),
        ),
      ),
    );
  }

  group('DemoMidpointDiagram Widget Tests', () {
    testWidgets(
      'renders diagram for valid healthy weight range and current weight',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 65.0,
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DemoMidpointDiagram), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (Widget widget) =>
                widget is CustomPaint &&
                widget.painter is DemoMidpointDiagramPainter,
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'animates smoothly when current weight changes',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 65.0,
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 60.0,
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();

        expect(find.byType(DemoMidpointDiagram), findsOneWidget);
      },
    );

    testWidgets(
      'hides diagram when inputs are invalid or missing',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 0.0,
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pumpAndSettle();

        final Finder diagramFinder = find.byType(DemoMidpointDiagram);
        expect(diagramFinder, findsOneWidget);
        expect(tester.getSize(diagramFinder), equals(Size.zero));
      },
    );

    testWidgets(
      'clamps heart position when weight is beyond stripe ends',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 30.0, // Below stripeStart
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DemoMidpointDiagram), findsOneWidget);

        await tester.pumpWidget(
          buildTestableWidget(
            currentWeight: 100.0, // Above stripeEnd
            midpointWeight: 63.0,
            minHealthyWeight: 53.7,
            maxHealthyWeight: 72.2,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DemoMidpointDiagram), findsOneWidget);
      },
    );
  });
}
