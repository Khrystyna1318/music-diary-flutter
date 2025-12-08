// lib/models/music_entry.dart
class MusicEntry {
  final String id;        // id документа в Firestore (може бути порожній локально)
  final String title;
  final String artist;
  final int rating;
  final String notes;
  final String coverUrl;

  const MusicEntry({
    this.id = '',
    required this.title,
    required this.artist,
    required this.rating,
    required this.notes,
    required this.coverUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
      'rating': rating,
      'notes': notes,
      'coverUrl': coverUrl,
    };
  }

  factory MusicEntry.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return MusicEntry(
      id: id,
      title: (map['title'] ?? '') as String,
      artist: (map['artist'] ?? '') as String,
      rating: (map['rating'] ?? 0 as int) is int
          ? (map['rating'] ?? 0 as int)
          : (map['rating'] as num).toInt(),
      notes: (map['notes'] ?? '') as String,
      coverUrl: (map['coverUrl'] ?? '') as String,
    );
  }
}
