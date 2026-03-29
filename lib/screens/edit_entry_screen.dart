import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';

class EditEntryScreen extends StatefulWidget {
  final MusicEntry entry;
  const EditEntryScreen({super.key, required this.entry});

  @override
  State<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends State<EditEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _artist;
  late final TextEditingController _notes;
  late final TextEditingController _cover;

  double _rating = 4;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;

    _title = TextEditingController(text: e.title);
    _artist = TextEditingController(text: e.artist);
    _notes = TextEditingController(text: e.notes);
    _cover = TextEditingController(text: e.coverUrl);
    _rating = e.rating.toDouble().clamp(1, 5);
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _notes.dispose();
    _cover.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updated = MusicEntry(
      id: widget.entry.id, // ✅ головне — зберігаємо id, щоб update знав документ
      title: _title.text.trim(),
      artist: _artist.text.trim(),
      rating: _rating.round().clamp(1, 5),
      notes: _notes.text.trim(),
      coverUrl: _cover.text.trim(),
    );

    setState(() => _saving = true);
    try {
      await context.read<EntriesProvider>().updateEntry(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Зміни збережено')),
      );

      Navigator.pop(context, updated); // ✅ повертаємо оновлений entry назад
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
                  AppTheme.backgroundGradientEnd,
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
            title: const Text('Редагувати запис'),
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
                            labelText: 'URL обкладинки (опціонально)',
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: Text(
                              _saving ? 'Збереження…' : 'Зберегти зміни',
                            ),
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
