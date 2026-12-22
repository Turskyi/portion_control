import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';
import 'package:portion_control/ui/home/widgets/height_record_unuploaded_view.dart';
import 'package:portion_control/ui/home/widgets/height_record_uploaded_view.dart';

class HeightRecordDialogContent extends StatelessWidget {
  const HeightRecordDialogContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (BuildContext context, HomeState state) {
          final String? photoPath = state.userDetails.heightRecordPhotoPath;
          final bool hasPhoto = photoPath != null && photoPath.isNotEmpty;
          if (hasPhoto) {
            return HeightRecordUploadedView(photoPath: photoPath);
          } else {
            return const HeightRecordUnuploadedView();
          }
        },
      ),
    );
  }
}
