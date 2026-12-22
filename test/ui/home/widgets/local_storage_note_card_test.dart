import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portion_control/application_services/blocs/home/home_bloc.dart';
import 'package:portion_control/application_services/blocs/menu/menu_bloc.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/enums/language.dart';
import 'package:portion_control/domain/models/body_weight.dart';
import 'package:portion_control/domain/models/food_weight.dart';
import 'package:portion_control/domain/models/user_details.dart';
import 'package:portion_control/ui/home/widgets/home_page_content.dart';

import '../../../helpers/translate_test_helper.dart';

class MockHomeBloc extends Mock implements HomeBloc {}

class MockMenuBloc extends Mock implements MenuBloc {}

void main() {
  late MockHomeBloc mockHomeBloc;
  late MockMenuBloc mockMenuBloc;
  late LocalizationDelegate delegate;

  setUpAll(() async {
    delegate = await setUpFlutterTranslateForTests();
  });

  setUp(() {
    mockHomeBloc = MockHomeBloc();
    mockMenuBloc = MockMenuBloc();
  });

  Widget buildTestableWidget() {
    return LocalizedApp(
      delegate,
      BetterFeedback(
        child: MaterialApp(
          home: Scaffold(
            body: MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<HomeBloc>.value(value: mockHomeBloc),
                BlocProvider<MenuBloc>.value(value: mockMenuBloc),
              ],
              child: const HomePageContent(),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Local-only storage section displays close button '
    'and dispatches DismissLocalStorageNotice when clicked',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final HomeState initialState = DetailsSubmittedState(
        userDetails: const UserDetails(
          heightInCm: 170.0,
          gender: Gender.preferNotToSay,
          dateOfBirth: null,
        ),
        bodyWeight: 70.0,
        yesterdayConsumedTotal: 0.0,
        bodyWeightEntries: const <BodyWeight>[],
        foodEntries: const <FoodWeight>[],
        portionControl: 2000.0,
        language: Language.en,
        date: DateTime(2026, 12, 20),
        hasWeightIncreaseProof: false,
        isLocalStorageNoticeDismissed: false,
      );

      final MenuState menuState = const MenuInitial(
        streakDays: 0,
        language: Language.en,
      );

      when(() => mockHomeBloc.state).thenReturn(initialState);
      when(() => mockHomeBloc.stream).thenAnswer(
        (_) => const Stream<HomeState>.empty(),
      );

      when(() => mockMenuBloc.state).thenReturn(menuState);
      when(() => mockMenuBloc.stream).thenAnswer(
        (_) => const Stream<MenuState>.empty(),
      );

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Verify the title "Local-only storage" is present.
      expect(find.text('Local-only storage'), findsOneWidget);

      // Verify the close button (x icon) is present.
      final Finder closeButton = find.widgetWithIcon(IconButton, Icons.close);
      expect(closeButton, findsOneWidget);

      // Tap the close button.
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      // Verify that DismissLocalStorageNotice was dispatched to HomeBloc.
      verify(
        () => mockHomeBloc.add(const DismissLocalStorageNotice()),
      ).called(1);
    },
  );

  testWidgets(
    'Local-only storage section is hidden when '
    'isLocalStorageNoticeDismissed is true',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final HomeState dismissedState = DetailsSubmittedState(
        userDetails: const UserDetails(
          heightInCm: 170.0,
          gender: Gender.preferNotToSay,
          dateOfBirth: null,
        ),
        bodyWeight: 70.0,
        yesterdayConsumedTotal: 0.0,
        bodyWeightEntries: const <BodyWeight>[],
        foodEntries: const <FoodWeight>[],
        portionControl: 2000.0,
        language: Language.en,
        date: DateTime(2026, 12, 20),
        hasWeightIncreaseProof: false,
        isLocalStorageNoticeDismissed: true,
      );

      final MenuState menuState = const MenuInitial(
        streakDays: 0,
        language: Language.en,
      );

      when(() => mockHomeBloc.state).thenReturn(dismissedState);
      when(() => mockHomeBloc.stream).thenAnswer(
        (_) => const Stream<HomeState>.empty(),
      );

      when(() => mockMenuBloc.state).thenReturn(menuState);
      when(() => mockMenuBloc.stream).thenAnswer(
        (_) => const Stream<MenuState>.empty(),
      );

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Verify that "Local-only storage" is NOT displayed.
      expect(find.text('Local-only storage'), findsNothing);
    },
  );
}
