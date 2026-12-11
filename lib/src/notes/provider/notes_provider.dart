import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_practice/src/login_screens/provider/auth_provider.dart';
import 'package:firebase_practice/src/notes/data/notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

// Null when logged out; rebuilt with the new uid when the user changes
final notesRepositoryProvider = Provider<NotesRepository?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  return NotesRepository(ref.watch(firestoreProvider), user.uid);
});