import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';

class DemoDisclaimerCard extends StatelessWidget {
  const DemoDisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final TextTheme textTheme = themeData.textTheme;

    return Card(
      color: themeData.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.info_outline,
              color: themeData.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                translate('demo_calculator.disclaimer'),
                style: textTheme.bodySmall?.copyWith(
                  color: themeData.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
