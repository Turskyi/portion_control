import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';

class HeightRecordSelectPhotoButton extends StatelessWidget {
  const HeightRecordSelectPhotoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      icon: const Icon(Icons.photo_library),
      label: Text(translate('user_details_widget.button_select_photo')),
      onPressed: () async {
        final ImagePicker picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: ImageSource.gallery,
        );
        if (image != null && context.mounted) {
          context.read<HomeBloc>().add(UpdateHeightRecordPhoto(image.path));
        }
      },
    );
  }
}
