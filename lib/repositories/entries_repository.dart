import '../models/music_entry.dart';
import '../services/entries_service.dart';

class EntriesRepository {
  EntriesRepository(this._service);

  final EntriesService _service;

  Stream<List<MusicEntry>> watchEntries() {
    return _service.entriesStream();
  }

  Future<void> addEntry(MusicEntry entry) {
    return _service.addEntry(entry);
  }

    Future<void> updateEntry(MusicEntry entry) {
    return _service.updateEntry(entry);
  }

  Future<void> deleteEntry(String entryId) {
    return _service.deleteEntry(entryId);
  }

}
