// lib/screens/add_entry_screen.dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/music_entry.dart';
import '../services/entries_service.dart';
import '../services/analytics_service.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _notes = TextEditingController();
  final _cover =
      TextEditingController(text: 'https://picsum.photos/seed/new/200/200');
  double _rating = 4;

  bool _saving = false;

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final entry = MusicEntry(
      title: _title.text.trim(),
      artist: _artist.text.trim(),
      rating: _rating.round().clamp(1, 5),
      notes: _notes.text.trim(),
      coverUrl: _cover.text.trim(),
    );

    setState(() => _saving = true);
    try {
      await EntriesService.instance.addEntry(entry);
      await AnalyticsService.instance.logCreateEntry(entry);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запис збережено')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка збереження: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.backgroundGradientStart,
                  AppTheme.backgroundGradientEnd
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: AppTheme.primaryColor,
            title: const Text('Додати запис'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _title,
                          decoration:
                              const InputDecoration(labelText: 'Назва треку'),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Вкажіть назву'
                                  : null,
                        ),
                        TextFormField(
                          controller: _artist,
                          decoration:
                              const InputDecoration(labelText: 'Виконавець'),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Вкажіть виконавця'
                                  : null,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Оцінка:'),
                            Expanded(
                              child: Slider(
                                value: _rating,
                                min: 1,
                                max: 5,
                                divisions: 4,
                                label: _rating.round().toString(),
                                onChanged: (v) =>
                                    setState(() => _rating = v),
                              ),
                            ),
                          ],
                        ),
                        TextFormField(
                          controller: _notes,
                          minLines: 3,
                          maxLines: 5,
                          decoration:
                              const InputDecoration(labelText: 'Нотатки'),
                        ),
                        TextFormField(
                          controller: _cover,
                          decoration: const InputDecoration(
                              labelText: 'URL обкладинки (опціонально)'),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Зберегти'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
