import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../models/music_entry.dart';
import '../providers/entries_provider.dart';
import 'edit_entry_screen.dart';

class DetailsScreen extends StatelessWidget {
  final MusicEntry entry;
  const DetailsScreen({super.key, required this.entry});

  Future<void> _delete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Видалити запис'),
        content: const Text('Ви впевнені, що хочете видалити цей запис?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await context.read<EntriesProvider>().deleteEntry(entry.id);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запис видалено')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка видалення: $e')),
      );
    }
  }

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditEntryScreen(entry: entry),
      ),
    );

    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запис оновлено')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const textColor = Colors.white;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: Text(entry.title),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.backgroundGradientStart,
              AppTheme.backgroundGradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Обкладинка
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.black12,
                  alignment: Alignment.center,
                  child: entry.coverUrl.isEmpty
                      ? Container(
                          height: 180,
                          color: Colors.black26,
                          child: const Icon(Icons.music_note,
                              size: 64, color: Colors.white),
                        )
                      : Image.network(
                          entry.coverUrl,
                          height: 180,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          cacheWidth: 512,
                          errorBuilder: (_, __, ___) => Container(
                            height: 180,
                            color: Colors.black26,
                            child: const Icon(Icons.music_note,
                                size: 64, color: Colors.white),
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Назва + виконавець
              Text(
                entry.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Text(
                entry.artist,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: textColor.withOpacity(0.85),
                ),
              ),

              const SizedBox(height: 8),

              // Оцінка
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < entry.rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Нотатки
              Text(
                entry.notes,
                style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
              ),

              const SizedBox(height: 32),

              // ====== КНОПКИ CRUD ======

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Редагувати запис'),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete),
                  label: const Text('Видалити запис'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
