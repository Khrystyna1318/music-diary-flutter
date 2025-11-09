import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';
import 'screens/loading_screen.dart';

void main() {
  runApp(const MusicDiaryApp());
}

class MusicDiaryApp extends StatelessWidget {
  const MusicDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Diary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: LoadingScreen.routeName,
      routes: {
        LoadingScreen.routeName: (_) => const LoadingScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        '/register': (_) => const RegisterScreen(),
      },
    );
  }
}
