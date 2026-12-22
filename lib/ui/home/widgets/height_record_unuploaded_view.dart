import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/home/widgets/height_record_select_photo_button.dart';

class HeightRecordUnuploadedView extends StatelessWidget {
  const HeightRecordUnuploadedView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          translate('user_details_widget.height_hint'),
          style: themeData.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12.0),
        Text(
          translate('user_details_widget.height_record_recommendation'),
          style: themeData.textTheme.bodyMedium?.copyWith(
            color: themeData.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16.0),
        const HeightRecordSelectPhotoButton(),
      ],
    );
  }
}
