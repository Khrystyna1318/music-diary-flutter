class MusicEntry {
  final String title;
  final String artist;
  final int rating; // 1..5
  final String notes;
  final String coverUrl;

  const MusicEntry({
    required this.title,
    required this.artist,
    required this.rating,
    required this.notes,
    required this.coverUrl,
  });
}
