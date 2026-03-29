// lib/main.dart
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'providers/entries_provider.dart';
import 'providers/theme_provider.dart';
import 'services/entries_service.dart';

import 'screens/loading_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';

import 'theme/app_theme.dart';
import 'repositories/entries_repository.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Crashlytics: тільки не для web (для Android/iOS/macOS)
  if (!kIsWeb) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        fatal: true,
      );
      return true;
    };
  }

  // ✅ Завантажуємо тему ДО runApp (щоб після рестарту вона відразу була правильна)
  final themeProvider = await ThemeProvider.create();

  runApp(MusicDiaryRoot(themeProvider: themeProvider));
}

class MusicDiaryRoot extends StatelessWidget {
  final ThemeProvider themeProvider;
  const MusicDiaryRoot({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => EntriesProvider(
            EntriesRepository(EntriesService.instance),
          )..startListening(),
        ),


        // Передаємо вже ініціалізований ThemeProvider
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const MusicDiaryApp(),
    );
  }
}

class MusicDiaryApp extends StatelessWidget {
  const MusicDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProv, _) {
        return MaterialApp(
          title: 'Music Diary',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProv.themeMode,
          initialRoute: LoadingScreen.routeName,
          routes: {
            LoadingScreen.routeName: (_) => const LoadingScreen(),
            LoginScreen.routeName: (_) => const LoginScreen(),
            HomeScreen.routeName: (_) => const HomeScreen(),
            '/register': (_) => const RegisterScreen(),
          },
        );
      },
    );
  }
}
