import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:athaar_app/api/auth_service.dart';
import 'package:athaar_app/home/tabs/home_tab/icons_button/events_list.dart';
import 'package:athaar_app/home/tabs/home_tab/icons_button/experience_near_you_screen.dart';
import 'package:athaar_app/home/tabs/tickets_tab/book_your_visit_screen1.dart';
import 'package:athaar_app/home/tabs/tickets_tab/tickets_tab.dart';
import 'package:athaar_app/models/scan_apis/api_service.dart';
import 'package:athaar_app/models/scan_apis/artifact_repository.dart';
import 'package:athaar_app/providers/app_theme_provider.dart';
import 'package:athaar_app/providers/tickets_provider.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_routes.dart';
import 'package:athaar_app/utils/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
// Screens
import 'home/auth/login/login_screen.dart';
import 'home/auth/registration/sign_in_screen.dart';
import 'home/home_screen.dart';
import 'home/onboarding/onboarding_screen.dart';
import 'home/tabs/home_tab/icons_button/museums_list.dart';

// Localization & Providers
import 'l10n/app_localizations.dart';
import 'providers/app_language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeProvider = AppThemeProvider();
  await themeProvider.loadTheme();

  // نحمّل توكن اللوجين المحفوظ (عشان مانسجّلش دخول كل مرة)
  await AuthService.instance.loadSavedToken();

  // نحمّل التذاكر المحفوظة في الموبايل قبل ما التطبيق يفتح
  await TicketsProvider.instance.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppLanguageProvider(),
        ),
        ChangeNotifierProvider.value(
          value: themeProvider,
        ),
      ],
      child: const MyApp(),
    ),
  );

  // Temporary API Test
  testApi();
}


Future<void> testApi() async {
  final api = ApiService();

  try {
    debugPrint('========== ATHAR API TEST ==========');

    final repository = ArtifactRepository(
      apiService: api,
    );

    final artifacts = await repository.getArtifacts();

    debugPrint('TOTAL ARTIFACTS: ${artifacts.length}');

    for (final artifact in artifacts) {
      debugPrint('--------------------------');

      debugPrint('ARTIFACT ID: ${artifact.artifactId}');

      debugPrint('CLASS NAME: ${artifact.className}');

      final content = artifact.getContent('en');

      debugPrint('NAME: ${content?.name}');

      debugPrint('DESCRIPTION: ${content?.text}');

      debugPrint('AUDIO URL: ${content?.audioUrl}');
    }

    debugPrint('--------------------------');
    debugPrint('========== TEST COMPLETED ==========');
  } on DioException catch (e) {
    debugPrint('========== API ERROR ==========');
    debugPrint('MESSAGE: ${e.message}');
    debugPrint('STATUS CODE: ${e.response?.statusCode}');
    debugPrint('RESPONSE: ${e.response?.data}');
  } catch (e, stackTrace) {
    debugPrint('========== UNKNOWN ERROR ==========');
    debugPrint('ERROR: $e');
    debugPrint('STACK TRACE: $stackTrace');
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider =
    context.watch<AppLanguageProvider>();

    final themeProvider =
    context.watch<AppThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.appTheme,

      // Material UI Compatibility
      builder: (context, child) {
        return MaterialUiCompatibilityBridge(
          child: child!,
        );
      },

      // Initial Screen
      home: AnimatedSplashScreen(
        splash: Image.asset(
          'assets/image/intro_splash_screen.gif',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('SPLASH ERROR: $error');

            return const Center(
              child: Text(
                'ATHAR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                ),
              ),
            );
          },
        ),
        splashIconSize: 350,
        centered: true,
        nextScreen: OnBoardingScreen(),
        backgroundColor: AppColors.blackColor,
        duration: 8000,
        splashTransition: SplashTransition.fadeTransition,
      ),
      initialRoute: AppRoutes.homeRouteScreen,

      // Routes
      routes: {
        AppRoutes.onBoardingRouteScreen: (context) =>
            OnBoardingScreen(),

        AppRoutes.homeRouteScreen: (context) =>
            HomeScreen(),

        AppRoutes.loginScreen: (context) =>
            LoginScreen(),

        AppRoutes.signinScreen: (context) =>
            SignInScreen(),

        AppRoutes.museumsScreen: (context) =>
            MuseumsList(),

        AppRoutes.eventsScreen: (context) =>
            EventsList(),

        AppRoutes.experienceScreen: (context) =>
            ExperienceNearYouScreen(),
        AppRoutes.bookingScreen: (context) =>
            BookYourVisitScreen1(),
        AppRoutes.bookingTab: (context) =>
            TicketsTab(),

        AppRoutes.museumsDetailsScreen: (context) {
          return const MuseumsList();
        },

      },

      // Localization
      localizationsDelegates:
      AppLocalizations.localizationsDelegates,

      supportedLocales:
      AppLocalizations.supportedLocales,

      locale: Locale(
        languageProvider.appLanguage,
      ),
    );
  }
}