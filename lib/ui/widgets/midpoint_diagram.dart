import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/home/widgets/midpoint_shimmer_text.dart';
import 'package:portion_control/ui/widgets/midpoint_diagram_painter.dart';

class MidpointDiagram extends StatelessWidget {
  const MidpointDiagram({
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
      final String midpointText =
          '${translate('healthy_weight.midpoint_prefix')}'
          '${midpointWeight.toStringAsFixed(1)}$kgSuffix';

      return TweenAnimationBuilder<double>(
        tween: Tween<double>(end: currentWeight),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        builder:
            (
              BuildContext context,
              double animatedWeight,
              Widget? child,
            ) {
              final String currentWeightText =
                  '${animatedWeight.toStringAsFixed(1)}$kgSuffix';

              return SizedBox(
                height: 140,
                width: double.infinity,
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double width = constraints.maxWidth;
                    final double halfRange =
                        (maxHealthyWeight - minHealthyWeight) / 2;
                    final double stripeStart =
                        midpointWeight - (2.5 * halfRange);
                    final double stripeEnd = midpointWeight + (2.5 * halfRange);
                    final double totalRange = stripeEnd - stripeStart;

                    final double rawFraction = totalRange > 0
                        ? (animatedWeight - stripeStart) / totalRange
                        : 0.5;
                    final double clampedFraction = rawFraction.clamp(0.0, 1.0);
                    final double heartCenterX = clampedFraction * width;

                    final TextPainter currentWeightPainter = TextPainter(
                      text: TextSpan(
                        text: currentWeightText,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: theme.textTheme.titleMedium?.fontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      textDirection: TextDirection.ltr,
                    )..layout();

                    final double maxLabelX = width - currentWeightPainter.width;
                    final double currentWeightLabelX = maxLabelX > 0
                        ? (heartCenterX - (currentWeightPainter.width / 2))
                              .clamp(0.0, maxLabelX)
                        : 0.0;

                    return Stack(
                      children: <Widget>[
                        ExcludeSemantics(
                          child: CustomPaint(
                            size: Size(width, 140),
                            painter: MidpointDiagramPainter(
                              currentWeight: animatedWeight,
                              midpointWeight: midpointWeight,
                              minHealthyWeight: minHealthyWeight,
                              maxHealthyWeight: maxHealthyWeight,
                              kgSuffix: kgSuffix,
                              midpointPrefix: midpointPrefix,
                              onSurfaceColor: theme.colorScheme.onSurface,
                              onSurfaceVariantColor:
                                  theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4.0,
                          left: currentWeightLabelX,
                          child: Text(
                            currentWeightText,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontSize: theme.textTheme.titleMedium?.fontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 110.0,
                          left: 0.0,
                          right: 0.0,
                          child: Center(
                            child: MidpointShimmerText(
                              text: midpointText,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              cycleDuration: const Duration(seconds: 10),
                              shimmerDuration: const Duration(
                                milliseconds: 4400,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
