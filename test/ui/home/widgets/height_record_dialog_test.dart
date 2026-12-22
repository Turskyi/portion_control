import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/enums/language.dart';
import 'package:portion_control/domain/models/body_weight.dart';
import 'package:portion_control/domain/models/food_weight.dart';
import 'package:portion_control/domain/models/user_details.dart';
import 'package:portion_control/ui/home/widgets/height_record_dialog.dart';
import 'package:portion_control/ui/home/widgets/height_record_select_photo_button.dart';
import 'package:portion_control/ui/home/widgets/height_record_uploaded_view.dart';

import '../../../helpers/translate_test_helper.dart';

class MockHomeBloc extends Mock implements HomeBloc {}

void main() {
  late MockHomeBloc mockHomeBloc;
  late LocalizationDelegate delegate;

  setUpAll(() async {
    delegate = await setUpFlutterTranslateForTests();
  });

  setUp(() {
    mockHomeBloc = MockHomeBloc();
  });

  Widget buildTestableWidget() {
    return LocalizedApp(
      delegate,
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<HomeBloc>.value(
            value: mockHomeBloc,
            child: const HeightRecordDialog(),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders unuploaded view with recommendation and select photo button when '
    'no photo path exists',
    (WidgetTester tester) async {
      final HomeState initialState = DetailsSubmittedState(
        userDetails: const UserDetails(
          heightInCm: 175.0,
          gender: Gender.preferNotToSay,
          dateOfBirth: null,
          heightRecordPhotoPath: null,
        ),
        bodyWeight: 70.0,
        yesterdayConsumedTotal: 0.0,
        bodyWeightEntries: const <BodyWeight>[],
        foodEntries: const <FoodWeight>[],
        portionControl: 2000.0,
        language: Language.en,
        date: DateTime(2026, 12, 20),
        hasWeightIncreaseProof: false,
      );

      when(() => mockHomeBloc.state).thenReturn(initialState);
      when(() => mockHomeBloc.stream).thenAnswer(
        (_) => const Stream<HomeState>.empty(),
      );

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Height'), findsOneWidget);
      expect(
        find.text(
          'We recommend uploading a photo of your official record, '
          'with actual number.',
        ),
        findsOneWidget,
      );
      expect(find.byType(HeightRecordSelectPhotoButton), findsOneWidget);
    },
  );

  testWidgets(
    'renders uploaded view with title and replace button when photo path '
    'exists',
    (WidgetTester tester) async {
      final HomeState initialState = DetailsSubmittedState(
        userDetails: const UserDetails(
          heightInCm: 175.0,
          gender: Gender.preferNotToSay,
          dateOfBirth: null,
          heightRecordPhotoPath: '/tmp/test_photo.jpg',
        ),
        bodyWeight: 70.0,
        yesterdayConsumedTotal: 0.0,
        bodyWeightEntries: const <BodyWeight>[],
        foodEntries: const <FoodWeight>[],
        portionControl: 2000.0,
        language: Language.en,
        date: DateTime(2026, 12, 20),
        hasWeightIncreaseProof: false,
      );

      when(() => mockHomeBloc.state).thenReturn(initialState);
      when(() => mockHomeBloc.stream).thenAnswer(
        (_) => const Stream<HomeState>.empty(),
      );

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Your most recent record'), findsOneWidget);
      expect(find.byType(HeightRecordUploadedView), findsOneWidget);
    },
  );
}
