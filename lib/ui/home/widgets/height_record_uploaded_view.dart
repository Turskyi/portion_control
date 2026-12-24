import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/ui/home/widgets/height_record_photo_image.dart';
import 'package:portion_control/ui/home/widgets/height_record_remove_photo_button.dart';
import 'package:portion_control/ui/home/widgets/height_record_replace_photo_button.dart';

class HeightRecordUploadedView extends StatelessWidget {
  const HeightRecordUploadedView({
    required this.photoPath,
    super.key,
  });

  final String photoPath;

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          translate('user_details_widget.title_most_recent_record'),
          style: themeData.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12.0),
        HeightRecordPhotoImage(photoPath: photoPath),
        const SizedBox(height: 12.0),
        const Row(
          children: <Widget>[
            Expanded(child: HeightRecordReplacePhotoButton()),
            SizedBox(width: 8.0),
            HeightRecordRemovePhotoButton(),
          ],
        ),
      ],
    );
  }
}
