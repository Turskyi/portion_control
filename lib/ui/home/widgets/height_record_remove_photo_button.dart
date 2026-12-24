import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';

class HeightRecordRemovePhotoButton extends StatelessWidget {
  const HeightRecordRemovePhotoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      icon: const Icon(Icons.delete_outline, size: 18),
      label: Text(translate('user_details_widget.button_remove_photo')),
      onPressed: () {
        context.read<HomeBloc>().add(const RemoveHeightRecordPhoto());
      },
    );
  }
}
