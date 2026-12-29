import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_practice/core/remote_config_service.dart';
import 'package:firebase_practice/src/notes/model/notes_model.dart';
import 'package:firebase_practice/src/notes/provider/notes_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class NotesPageState {
  const NotesPageState({
    this.notes = const [],
    this.lastDoc,
    this.hasMore = true,
    this.loading = false,
    this.error,
  });

  final List<Note> notes;
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;
  final bool loading;
  final String? error;

  NotesPageState copyWith({
    List<Note>? notes,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
    bool? hasMore,
    bool? loading,
    String? error,
  }) {
    return NotesPageState(
      notes: notes ?? this.notes,
      lastDoc: lastDoc ?? this.lastDoc,
      hasMore: hasMore ?? this.hasMore,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class NotesPageController extends Notifier<NotesPageState> {
  @override
  NotesPageState build() {
    ref.watch(notesRepositoryProvider); // reset when the user changes
    Future.microtask(loadFirst);
    return const NotesPageState(loading: true);
  }

   Future<void> loadFirst() async {
    final repo = ref.read(notesRepositoryProvider);
    if (repo == null) return;
    final size = ref.read(remoteConfigProvider).pageSize;
    state = const NotesPageState(loading: true);
    try {
      final page = await repo.fetchPage(limt: size);
      state = NotesPageState(
        notes: page.notes,
        lastDoc: page.lastDoc,
        hasMore: page.hasMore,
      );
    } catch (e) {
      state = NotesPageState(hasMore: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    final repo = ref.read(notesRepositoryProvider);
    if (repo == null || state.loading || !state.hasMore) return;
    final size = ref.read(remoteConfigProvider).pageSize;
    state = state.copyWith(loading: true);
    try {
      final page = await repo.fetchPage(startAfter: state.lastDoc, limt: size);
      state = state.copyWith(
        notes: [...state.notes, ...page.notes],
        lastDoc: page.lastDoc,
        hasMore: page.hasMore,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(loading: false, hasMore: false, error: e.toString());
    }
  }
}

final notesPageProvider =
    NotifierProvider<NotesPageController, NotesPageState>(
        NotesPageController.new);