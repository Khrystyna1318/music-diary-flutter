import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/music_entry.dart';
import '../repositories/entries_repository.dart';

enum EntriesStatus { idle, loading, data, error }

class EntriesProvider extends ChangeNotifier {
  final EntriesRepository _repo;
  EntriesProvider(this._repo);


  EntriesStatus status = EntriesStatus.idle;
  String? errorMessage;
  List<MusicEntry> entries = [];

  StreamSubscription<List<MusicEntry>>? _sub;

  void startListening() {
    if (_sub != null) return;

    status = EntriesStatus.loading;
    errorMessage = null;
    notifyListeners();

    _sub = _repo.watchEntries().listen(
      (data) {
        entries = data;
        status = EntriesStatus.data;
        notifyListeners();
      },
      onError: (e) {
        status = EntriesStatus.error;
        errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void retry() {
    disposeStream();
    startListening();
  }

  void disposeStream() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    disposeStream();
    super.dispose();
  }

  Future<void> deleteEntry(String id) async {
  await _repo.deleteEntry(id);
  }
  Future<void> updateEntry(MusicEntry entry) async {
    await _repo.updateEntry(entry);
  }

}
