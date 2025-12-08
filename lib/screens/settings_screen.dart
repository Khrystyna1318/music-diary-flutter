import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _testCrash(BuildContext context) async {
    if (kIsWeb) {
      // У браузері просто показуємо підказку
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Crashlytics не відправляє краші з web.\n'
            'Для тестового репорту запусти додаток на Android / емуляторі '
            'і натисни цю кнопку там.',
          ),
          duration: Duration(seconds: 4),
        ),
      );
    } else {
      // Android / iOS / desktop – справжній краш
      FirebaseCrashlytics.instance.crash(); // БЕЗ await
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Налаштування'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.bug_report),
            title: const Text('Надіслати тестовий краш у Crashlytics'),
            subtitle: const Text(
              'На web покаже підказку, на Android/iOS – згенерує падіння',
            ),
            onTap: () => _testCrash(context),
          ),
          // тут можуть бути інші налаштування
        ],
      ),
    );
  }
}
