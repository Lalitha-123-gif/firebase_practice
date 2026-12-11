

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_practice/src/notes/model/notes_model.dart';

class NotePage {
  final List<Note> notes;
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;
  const NotePage({
    required this.notes,
    required this.lastDoc,
    required this.hasMore,
  });
}

class NotesRepository {
  final FirebaseFirestore _db;
  final String _uid;

  NotesRepository(this._db, this._uid);

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _col =>
      _userDoc.collection('notes');

  Future<NotePage> fetchPage({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limt = 10,
  }) async {
     
    Query<Map<String, dynamic>> query = _col
        .orderBy("isPinned", descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limt);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    return NotePage(
      notes: snap.docs.map(Note.fromDoc).toList(),
      lastDoc: snap.docs.isEmpty ? null : snap.docs.last,
      hasMore: snap.docs.length == limt,
    );
  }

  Future<List<Note>> searchTitile(String searchText) async {
    final text = searchText.trim();

    final snap = await _col
        .orderBy('titleLower')
        .startAt([text])
        .endAt(['$text\uf8ff'])
        .limit(20)
        .get();
    return snap.docs.map(Note.fromDoc).toList();
  }

  Stream<List<Note>> watchNotes() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Note.fromDoc).toList());
  }

  Future<void> addNote({required String title, required String content}) {
    final noteRef = _col.doc();
    return _db.runTransaction((tx) async {
      final userSnap = await tx.get(_userDoc);
      final count = (userSnap.data()?['noteCount'] as int?) ?? 0;
      tx.set(noteRef, {
        'title': title,
        'titleLower': title.toLowerCase(),
        'content': content,
        'isPinned': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      tx.set(_userDoc, {'noteCount': count + 1}, SetOptions(merge: true));
    });
  }

  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
  }) {
    return _col.doc(id).update({
      'title': title,
      'titleLower': title.toLowerCase(),

      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setPinned(String id, bool pinned) {
    return _col.doc(id).update({'isPinned': true});
  }

  Future<void> deleteNote({required String id}) {
    final batch = _db.batch();
    batch.delete(_col.doc(id));
    batch.set(_userDoc, {
      'noteCount': FieldValue.increment(-1),
    }, SetOptions(merge: true));
    return batch.commit();
  }

  Future<void> deleteAllNotes() async {
    while (true) {
      final snap = await _col.limit(400).get();
      if (snap.docs.isEmpty) {
        break;
      }
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await _userDoc.set({'noteCount': 0}, SetOptions(merge: true));
  }

  Future<void>backfillNotes()async {
    final snap = await _col.get();
    final batch=_db.batch();
    for(final doc in snap.docs){
      final data=doc.data();
      batch.update(doc.reference,{
        'titleLower':((data['title'] as String?)??'').toLowerCase(),
        'isPinned': data['isPinned'] ?? false,
      });
    }
    await batch.commit();

  }
}
