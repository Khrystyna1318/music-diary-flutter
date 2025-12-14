import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/music_entry.dart';

class EntriesService {
  EntriesService._();
  static final EntriesService instance = EntriesService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Користувач не увійшов у систему');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _userEntriesCol {
    return _db.collection('users').doc(_uid).collection('entries');
  }

  /// Стрім списку записів користувача
  Stream<List<MusicEntry>> entriesStream() {
    return _userEntriesCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) => MusicEntry.fromMap(
                  doc.data(),
                  id: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// Додати запис у Firestore
  Future<void> addEntry(MusicEntry entry) async {
    await _userEntriesCol.add({
      ...entry.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
    /// Оновити запис у Firestore
  Future<void> updateEntry(MusicEntry entry) async {
    if (entry.id.isEmpty) {
      throw ArgumentError('entry.id порожній — неможливо оновити документ');
    }
    await _userEntriesCol.doc(entry.id).update({
      ...entry.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Видалити запис у Firestore
  Future<void> deleteEntry(String entryId) async {
    await _userEntriesCol.doc(entryId).delete();
  }

}
