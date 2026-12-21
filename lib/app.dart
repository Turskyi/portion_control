import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portion_control/application_services/blocs/menu/menu_bloc.dart';
import 'package:portion_control/di/dependencies_scope.dart';
import 'package:portion_control/env/env.dart';
import 'package:portion_control/res/constants/constants.dart' as constants;
import 'package:portion_control/res/resources.dart';
import 'package:portion_control/router/navigator.dart';
import 'package:resend/resend.dart';

class App extends StatelessWidget {
  const App({
    required this.routeMap,
    super.key,
  });

  final Map<String, WidgetBuilder> routeMap;

  @override
  Widget build(BuildContext context) {
    Resend(apiKey: Env.resendApiKey);
    final LocalizationDelegate localizationDelegate = LocalizedApp.of(
      context,
    ).delegate;

    final String initialRoute = DependenciesScope.of(context).initialRoute;

    return LocalizationProvider(
      state: LocalizationProvider.of(context).state,
      child: Resources(
        child: BlocBuilder<MenuBloc, MenuState>(
          builder: (BuildContext _, MenuState state) {
            return MaterialApp(
              navigatorKey: navigatorKey,
              title: constants.kAppName,
              localizationsDelegates: <LocalizationsDelegate<Object>>[
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                localizationDelegate,
              ],
              supportedLocales: localizationDelegate.supportedLocales,
              locale: localizationDelegate.currentLocale,
              debugShowCheckedModeBanner: false,
              themeMode: state.themeMode,
              theme: ThemeData(
                brightness: Brightness.light,
                textTheme: ThemeData.light().textTheme.apply(
                  fontFamily: GoogleFonts.comfortaa().fontFamily,
                ),
                colorScheme: ColorScheme.fromSeed(
                  // Seed color for the palette.
                  seedColor: const Color(0xFFE99CBF),
                  // Override primary color (border outline, input label).
                  primary: Colors.pinkAccent,
                  // Background gradient center.
                  surface: const Color(0xFFFFF0F5),
                  // Background gradient edge.
                  secondary: const Color(0xFFD47A9B),
                  // Success/Healthy color.
                  tertiary: Colors.green,
                  // Obese color.
                  error: Colors.red,
                  // Underweight color.
                  primaryContainer: Colors.blue,
                  // Overweight color.
                  secondaryContainer: Colors.orange,
                ),
              ),
              darkTheme: ThemeData(
                brightness: Brightness.dark,
                textTheme: ThemeData.dark().textTheme.apply(
                  fontFamily: GoogleFonts.comfortaa().fontFamily,
                ),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFFE99CBF),
                  brightness: Brightness.dark,
                  primary: Colors.pinkAccent,
                  surface: const Color(0xFF121212),
                  secondary: const Color(0xFF4A1A2C),
                  tertiary: Colors.greenAccent,
                  error: Colors.redAccent,
                  primaryContainer: Colors.blueAccent,
                  secondaryContainer: Colors.orangeAccent,
                ),
              ),
              // On web, pass null so `MaterialApp` reads the browser URL as the
              // initial route (together with `usePathUrlStrategy` in
              // `main.dart` this enables Google to crawl deep-linked pages
              // individually).
              // On mobile, use the computed initial route (onboarding or home).
              initialRoute: kIsWeb ? null : initialRoute,
              routes: routeMap,
            );
          },
        ),
      ),
    );
  }
}
