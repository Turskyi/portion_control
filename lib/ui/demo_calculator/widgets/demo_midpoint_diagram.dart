import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/demo_calculator/widgets/demo_midpoint_diagram_painter.dart';

class DemoMidpointDiagram extends StatelessWidget {
  const DemoMidpointDiagram({
    super.key,
    required this.currentWeight,
    required this.midpointWeight,
    required this.minHealthyWeight,
    required this.maxHealthyWeight,
  });

  final double currentWeight;
  final double midpointWeight;
  final double minHealthyWeight;
  final double maxHealthyWeight;

  @override
  Widget build(BuildContext context) {
    if (currentWeight > 0 &&
        midpointWeight > 0 &&
        minHealthyWeight < maxHealthyWeight) {
      final ThemeData theme = Theme.of(context);
      final String kgSuffix = translate('healthy_weight.kg_suffix');
      final String rawPrefix = translate('healthy_weight.midpoint_prefix');
      final String midpointPrefix = rawPrefix.replaceAll(':', '').trim();

      return ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: currentWeight),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          builder:
              (
                BuildContext context,
                double animatedWeight,
                Widget? child,
              ) {
                return SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: DemoMidpointDiagramPainter(
                      currentWeight: animatedWeight,
                      midpointWeight: midpointWeight,
                      minHealthyWeight: minHealthyWeight,
                      maxHealthyWeight: maxHealthyWeight,
                      kgSuffix: kgSuffix,
                      midpointPrefix: midpointPrefix,
                      onSurfaceColor: theme.colorScheme.onSurface,
                      onSurfaceVariantColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
