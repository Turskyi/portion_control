import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';
import 'package:portion_control/ui/home/widgets/height_record_dialog_content.dart';

class HeightRecordDialog extends StatelessWidget {
  const HeightRecordDialog({super.key});

  static Future<void> show(BuildContext context) {
    final HomeBloc homeBloc = context.read<HomeBloc>();
    return showDialog<void>(
      context: context,
      builder: (BuildContext _) {
        return BlocProvider<HomeBloc>.value(
          value: homeBloc,
          child: const HeightRecordDialog(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        translate('user_details_widget.label_height'),
      ),
      content: const SingleChildScrollView(
        child: HeightRecordDialogContent(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(translate('button.ok')),
        ),
      ],
    );
  }
}
