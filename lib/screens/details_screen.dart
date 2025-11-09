import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/music_entry.dart';

class DetailsScreen extends StatelessWidget {
  final MusicEntry entry;
  const DetailsScreen({super.key, required this.entry});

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
            colors: [AppTheme.backgroundGradientStart, AppTheme.backgroundGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // НЕ розтягувати до великої висоти → менше мила
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.black12,
                  alignment: Alignment.center,
                  child: Image.network(
                    entry.coverUrl,
                    height: 180, // було ~220+, робимо компактніше
                    fit: BoxFit.contain, // замість cover (менше масштабування)
                    filterQuality: FilterQuality.high,
                    // підказка кешеві, щоб тягнути не надто мале зображення
                    cacheWidth: 512,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180,
                      color: Colors.black26,
                      child: const Icon(Icons.music_note, size: 64, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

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
              Text(
                entry.notes,
                style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Поділитися — демо')),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Поділитися'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
