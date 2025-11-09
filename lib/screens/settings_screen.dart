import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _wifiOnly = true;
  bool _explicitFilter = false;
  bool _darkModeDemo = false; // демо-перемикач, тема лишається як у AppTheme

  void _save() {
    // тут у майбутньому — збереження в локальне сховище/БД
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Налаштування збережено (демо)')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: const Text('Налаштування'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.backgroundGradientStart, AppTheme.backgroundGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Сповіщення'),
                      subtitle: const Text('Нагадування про нові записи/оцінки'),
                      value: _notifications,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                    const Divider(height: 0),
                    SwitchListTile(
                      title: const Text('Синхронізація лише через Wi-Fi'),
                      value: _wifiOnly,
                      onChanged: (v) => setState(() => _wifiOnly = v),
                    ),
                    const Divider(height: 0),
                    SwitchListTile(
                      title: const Text('Фільтр explicit-контенту'),
                      value: _explicitFilter,
                      onChanged: (v) => setState(() => _explicitFilter = v),
                    ),
                    const Divider(height: 0),
                    SwitchListTile(
                      title: const Text('Темний режим (демо)'),
                      subtitle: const Text('Візуально не перемикає тему в цьому прикладі'),
                      value: _darkModeDemo,
                      onChanged: (v) => setState(() => _darkModeDemo = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Про застосунок'),
                  subtitle: const Text('Music Diary • версія 1.0.0 (демо)'),
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Зберегти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
