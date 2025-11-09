import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/music_entry.dart';
import 'login_screen.dart';
import 'details_screen.dart';
import 'add_entry_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // стартові демо-дані
  final List<MusicEntry> _items = [
    const MusicEntry(
      title: 'Bohemian Rhapsody',
      artist: 'Queen',
      rating: 5,
      notes: 'An absolute masterpiece! The operatic section gives me chills every time.',
      coverUrl: 'https://picsum.photos/seed/queen/200/200',
    ),
    const MusicEntry(
      title: 'Stairway to Heaven',
      artist: 'Led Zeppelin',
      rating: 5,
      notes: 'The guitar solo is legendary. Perfect for late-night listening.',
      coverUrl: 'https://picsum.photos/seed/zeppelin/200/200',
    ),
    const MusicEntry(
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      rating: 4,
      notes: '80s synthwave vibes! Great for driving at night.',
      coverUrl: 'https://picsum.photos/seed/weeknd/200/200',
    ),
  ];

  String _query = '';
  final _searchController = TextEditingController();

  List<MusicEntry> get _filtered {
    if (_query.trim().isEmpty) return _items;
    final q = _query.toLowerCase();
    return _items.where((e) =>
      e.title.toLowerCase().contains(q) ||
      e.artist.toLowerCase().contains(q) ||
      e.notes.toLowerCase().contains(q)
    ).toList();
  }

  Future<void> _openAdd() async {
    final result = await Navigator.push<MusicEntry>(
      context,
      MaterialPageRoute(builder: (_) => const AddEntryScreen()),
    );
    if (result != null) {
      setState(() => _items.insert(0, result));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Додано: ${result.title}')),
      );
    }
  }

  void _openDetails(MusicEntry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(entry: entry)),
    );
  }

  void _logout() => Navigator.pushReplacementNamed(context, LoginScreen.routeName);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      drawer: _AppDrawer(onLogout: _logout),
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: const Text('Music Diary — Головна'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentColor,
        onPressed: _openAdd,
        child: const Icon(Icons.add, color: Colors.white),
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
          child: Column(
            children: [
              // пошук
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    filled: true,
                    hintText: 'Пошук пісень, виконавців або нотаток',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Очистити',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
              // список
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _EntryCard(
                    entry: _filtered[i],
                    onTap: () => _openDetails(_filtered[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final MusicEntry entry;
  final VoidCallback onTap;
  const _EntryCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 6,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  entry.coverUrl,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 64,
                    height: 64,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.music_note, size: 32),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(entry.artist,
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(i < entry.rating ? Icons.star : Icons.star_border,
                            size: 18, color: Colors.amber),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(entry.notes, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Опції',
                onSelected: (v) => ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('$v — поки що демо 🙂'))),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Редагувати', child: Text('Редагувати')),
                  PopupMenuItem(value: 'Поділитися', child: Text('Поділитися')),
                  PopupMenuItem(value: 'Видалити', child: Text('Видалити')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final VoidCallback onLogout;
  const _AppDrawer({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: AppTheme.primaryColor),
              accountName: Text('Khrystyna Shkirliak'),
              accountEmail: Text('demo@musicdiary.test'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text('KS', style: TextStyle(color: AppTheme.primaryColor)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Головна'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Налаштування'),
              onTap: () {
                Navigator.pop(context); // закрити Drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),

            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Вийти'),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}
