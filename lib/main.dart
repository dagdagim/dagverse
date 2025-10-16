// Update lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme/theme_cubit.dart';
import 'providers/auth_provider.dart';
import 'data/services/firebase_service.dart';
import 'data/services/app_config_service.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/home/home_screen.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Kick off initialization in the background so the UI can render immediately.
  _initializeAppSafely();
  runApp(const DagverseApp());
}

Future<void> _initializeApp() async {
  // Initialize Google Fonts
  // Avoid runtime network font fetching to prevent crashes when offline
  GoogleFonts.config.allowRuntimeFetching = false;
  
  // Initialize Firebase
  await FirebaseService.initialize();
  
  // Initialize app configuration
  await AppConfigService.init();
  await _initializeAppConfig();
  
  // Schedule daily notifications if enabled
  // Temporarily disabled periodic notifications to avoid Android 14+
  // exact alarm restrictions causing init failures. We'll re-enable
  // behind a user-controlled toggle in-app.
  // if (await AppConfigService.notificationsEnabled) {
  //   await FirebaseService.scheduleDailyNotification();
  // }
}

Future<void> _initializeAppConfig() async {
  // Set default preferences on first launch
  if (await AppConfigService.isFirstLaunch) {
    await AppConfigService.setDarkMode(true);
    await AppConfigService.setNotificationsEnabled(false);
    await AppConfigService.setFirstLaunch(false);
  }
}

class DagverseApp extends StatelessWidget {
  const DagverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit()..initializeTheme(),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              return MaterialApp(
                title: 'Dagverse - AI Innovation Hub',
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: state.themeMode,
                debugShowCheckedModeBanner: false,
                initialRoute: '/splash',
                routes: {
                  '/splash': (context) => const SplashScreen(),
                  '/welcome': (context) => const WelcomeScreen(),
                  '/signin': (context) => const SignInScreen(),
                  '/signup': (context) => const SignUpScreen(),
                  '/home': (context) => const HomeScreen(),
                },
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(1.0),
                    ),
                    child: child!,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Run initialization with error handling and without blocking runApp.
Future<void> _initializeAppSafely() async {
  try {
    await _initializeApp();
  } catch (e, st) {
    // Never let initialization failures prevent the UI from rendering.
    // Log the error for debugging.
    // ignore: avoid_print
    print('App initialization failed: $e');
    // ignore: avoid_print
    print(st);
  }
}