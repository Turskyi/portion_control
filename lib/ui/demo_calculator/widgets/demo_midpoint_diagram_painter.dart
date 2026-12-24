import 'dart:math' as math;

import 'package:flutter/material.dart';

class DemoMidpointDiagramPainter extends CustomPainter {
  const DemoMidpointDiagramPainter({
    required this.currentWeight,
    required this.midpointWeight,
    required this.minHealthyWeight,
    required this.maxHealthyWeight,
    required this.kgSuffix,
    required this.midpointPrefix,
    required this.onSurfaceColor,
    required this.onSurfaceVariantColor,
  });

  final double currentWeight;
  final double midpointWeight;
  final double minHealthyWeight;
  final double maxHealthyWeight;
  final String kgSuffix;
  final String midpointPrefix;
  final Color onSurfaceColor;
  final Color onSurfaceVariantColor;

  static const double _stripeHeight = 36.0;
  static const double _heartSize = 60.0;
  static const double _tickWidth = 4.0;
  static const double _tickHeight = 54.0;
  static const double _bracketThickness = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width > 0) {
      final double availableStripeWidth = size.width;
      final double halfRange = (maxHealthyWeight - minHealthyWeight) / 2;
      if (halfRange > 0) {
        final double stripeStart = midpointWeight - (2.5 * halfRange);
        final double stripeEnd = midpointWeight + (2.5 * halfRange);
        final double totalRange = stripeEnd - stripeStart;

        final double rawFraction = totalRange > 0
            ? (currentWeight - stripeStart) / totalRange
            : 0.5;
        final double clampedFraction = rawFraction.clamp(0.0, 1.0);

        final double stripeLeft = 0.0;
        final double stripeRight = size.width;
        final double tickCenterX = size.width / 2;
        final double heartCenterX = clampedFraction * availableStripeWidth;

        final double topLabelY = 4.0;
        final double stripeCenterY = 60.0;
        final double bracketTopY = 100.0;
        final double bottomLabelY = 110.0;

        // 1. Current weight label above heart
        final String currentWeightText =
            '${currentWeight.toStringAsFixed(1)}$kgSuffix';
        final TextPainter currentWeightPainter = TextPainter(
          text: TextSpan(
            text: currentWeightText,
            style: TextStyle(
              color: onSurfaceColor,
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final double maxCurrentWeightLabelX =
            size.width - currentWeightPainter.width;
        final double currentWeightLabelX = maxCurrentWeightLabelX > 0
            ? (heartCenterX - (currentWeightPainter.width / 2)).clamp(
                0.0,
                maxCurrentWeightLabelX,
              )
            : 0.0;
        currentWeightPainter.paint(
          canvas,
          Offset(currentWeightLabelX, topLabelY),
        );

        // 2. Horizontal gradient stripe
        final Rect stripeRect = Rect.fromLTRB(
          stripeLeft,
          stripeCenterY - (_stripeHeight / 2),
          stripeRight,
          stripeCenterY + (_stripeHeight / 2),
        );
        final RRect stripeRRect = RRect.fromRectAndRadius(
          stripeRect,
          const Radius.circular(_stripeHeight / 2),
        );

        final Paint stripePaint = Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0xFFE53935), // 0%
              Color(0xFFFDD835), // 20%
              Color(0xFF43A047), // 30%
              Color(0xFF43A047), // 70%
              Color(0xFFFDD835), // 80%
              Color(0xFFE53935), // 100%
            ],
            stops: <double>[0.0, 0.20, 0.30, 0.70, 0.80, 1.0],
          ).createShader(stripeRect);

        canvas.drawRRect(stripeRRect, stripePaint);

        // 3. Midpoint tick shadow & tick fill
        final Rect tickRect = Rect.fromLTRB(
          tickCenterX - (_tickWidth / 2),
          stripeCenterY - (_tickHeight / 2),
          tickCenterX + (_tickWidth / 2),
          stripeCenterY + (_tickHeight / 2),
        );
        final RRect tickRRect = RRect.fromRectAndRadius(
          tickRect,
          const Radius.circular(_tickWidth / 2),
        );

        final Paint tickShadowPaint = Paint()
          ..color = const Color(0x4D000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
        canvas.drawRRect(
          tickRRect.shift(const Offset(0.0, 2.0)),
          tickShadowPaint,
        );

        final Paint tickPaint = Paint()..color = const Color(0xFFFFFFFF);
        canvas.drawRRect(tickRRect, tickPaint);

        // 4. Bracket below stripe (if diff >= 1.0 kg)
        final double weightDiff = (currentWeight - midpointWeight).abs();
        if (weightDiff >= 1.0) {
          final double bracketLeft = math.min(tickCenterX, heartCenterX);
          final double bracketRight = math.max(tickCenterX, heartCenterX);

          if ((bracketRight - bracketLeft) > 0.5) {
            final Rect bracketRect = Rect.fromLTRB(
              bracketLeft,
              bracketTopY,
              bracketRight,
              bracketTopY + _bracketThickness,
            );
            final RRect bracketRRect = RRect.fromRectAndRadius(
              bracketRect,
              const Radius.circular(_bracketThickness / 2),
            );
            final Paint bracketPaint = Paint()..color = onSurfaceVariantColor;
            canvas.drawRRect(bracketRRect, bracketPaint);
          }
        }

        // 5. Heart shadow & heart vector fill
        final Path heartPath = _createHeartPath(
          center: Offset(heartCenterX, stripeCenterY),
          size: _heartSize,
        );

        final Paint shadowPaint = Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
        canvas.drawPath(
          heartPath.shift(const Offset(0.0, 4.0)),
          shadowPaint,
        );

        final Paint heartPaint = Paint()
          ..color = const Color(0xFFE53935)
          ..style = PaintingStyle.fill;
        canvas.drawPath(heartPath, heartPaint);

        // 6. Midpoint label centered on tick
        final String midpointLabelText =
            '$midpointPrefix ${midpointWeight.toStringAsFixed(1)}$kgSuffix';
        final TextPainter midpointPainter = TextPainter(
          text: TextSpan(
            text: midpointLabelText,
            style: TextStyle(
              color: onSurfaceVariantColor,
              fontSize: 14.0,
              fontWeight: FontWeight.normal,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final double maxMidpointLabelX = size.width - midpointPainter.width;
        final double midpointLabelX = maxMidpointLabelX > 0
            ? (tickCenterX - (midpointPainter.width / 2)).clamp(
                0.0,
                maxMidpointLabelX,
              )
            : 0.0;
        midpointPainter.paint(
          canvas,
          Offset(midpointLabelX, bottomLabelY),
        );
      }
    }
  }

  Path _createHeartPath({required Offset center, required double size}) {
    final Path path = Path();
    path.moveTo(30.0, 16.5);
    path.cubicTo(21.0, 3.0, 3.0, 3.0, 3.0, 23.0);
    path.cubicTo(3.0, 40.0, 18.0, 50.0, 30.0, 58.5);
    path.cubicTo(42.0, 50.0, 57.0, 40.0, 57.0, 23.0);
    path.cubicTo(57.0, 3.0, 39.0, 3.0, 30.0, 16.5);
    path.close();

    final Rect bounds = path.getBounds();
    final double scaleX = size / bounds.width;
    final double scaleY = size / bounds.height;

    final Matrix4 matrix = Matrix4.identity()
      ..translate(
        center.dx - (size / 2),
        center.dy - (size / 2),
      )
      ..scale(scaleX, scaleY)
      ..translate(-bounds.left, -bounds.top);

    return path.transform(matrix.storage);
  }

  @override
  bool shouldRepaint(covariant DemoMidpointDiagramPainter oldDelegate) {
    return oldDelegate.currentWeight != currentWeight ||
        oldDelegate.midpointWeight != midpointWeight ||
        oldDelegate.minHealthyWeight != minHealthyWeight ||
        oldDelegate.maxHealthyWeight != maxHealthyWeight ||
        oldDelegate.kgSuffix != kgSuffix ||
        oldDelegate.midpointPrefix != midpointPrefix ||
        oldDelegate.onSurfaceColor != onSurfaceColor ||
        oldDelegate.onSurfaceVariantColor != onSurfaceVariantColor;
  }
}
