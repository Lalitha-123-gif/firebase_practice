import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_practice/core/firebase_messages.dart';
import 'package:firebase_practice/core/remote_config_service.dart';
import 'package:firebase_practice/src/login_screens/provider/auth_provider.dart';
import 'package:firebase_practice/src/notes/model/notes_model.dart';
import 'package:firebase_practice/src/notes/presentation/note_page_controller.dart';
import 'package:firebase_practice/src/notes/provider/notes_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _scroll = ScrollController();
  final _searchCtrl = TextEditingController();
  List<Note>? _results; // null = not searching

  @override
  void initState() {
    super.initState();
     MessagingService().init();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        ref.read(notesPageProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await ref.read(notesPageProvider.notifier).loadFirst();
    if (_searchCtrl.text.trim().isNotEmpty) await _search(_searchCtrl.text);
  }

  Future<void> _search(String text) async {
    if (text.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }
    final repo = ref.read(notesRepositoryProvider);
    final found = await repo?.searchTitile(text) ?? [];
    if (mounted) setState(() => _results = found);
  }

  Future<void> _showNoteDialog({Note? note}) async {
    final titleCtrl = TextEditingController(text: note?.title);
    final contentCtrl = TextEditingController(text: note?.content);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(note == null ? 'New note' : 'Edit note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Content'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );

    if (saved != true) return;
    final title = titleCtrl.text.trim();
    final content = contentCtrl.text.trim();
    if (title.isEmpty && content.isEmpty) return;

    final repo = ref.read(notesRepositoryProvider);
    if (repo == null) return;

    if (note == null) {
      await repo.addNote(title: title, content: content);
      await FirebaseAnalytics.instance.logEvent(
    name: 'note_created',
    parameters: {'title_length': title.length},
  );
    } else {
      await repo.updateNote(id: note.id, title: title, content: content);
    }
   
    await _refresh();
  }

  Future<void> _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all notes?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete all')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(notesRepositoryProvider)?.deleteAllNotes();
    _searchCtrl.clear();
    setState(() => _results = null);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(notesPageProvider);
    final searching = _results != null;
    final list = _results ?? page.notes;
    final repo = ref.watch(notesRepositoryProvider);
    final banner = ref.watch(remoteConfigProvider).banner;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete_all') _confirmDeleteAll();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete_all', child: Text('Delete all')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (banner.isNotEmpty)
  Container(
    width: double.infinity,
    color: Colors.amber.shade100,
    padding: const EdgeInsets.all(10),
    child: Text(banner),
  ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onSubmitted: _search,
              onChanged: (v) {
                if (v.isEmpty) setState(() => _results = null);
              },
              decoration: const InputDecoration(
                hintText: 'Search by title (press Enter)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildList(page, list, searching, repo)),
        ],
      ),
    );
  }

  Widget _buildList(
    NotesPageState page,
    List<Note> list,
    bool searching,
    dynamic repo,
  ) {
    if (page.error != null && list.isEmpty && !searching) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('Error: ${page.error}'),
      ));
    }
    if (page.loading && list.isEmpty && !searching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return Center(
          child: Text(searching ? 'No matching notes.' : 'No notes yet. Tap + to add one.'));
    }

    final showFooter = !searching && (page.hasMore || page.loading);

    return ListView.separated(
      controller: _scroll,
      itemCount: list.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == list.length) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: page.loading
                  ? const CircularProgressIndicator()
                  : TextButton(
                      onPressed: () =>
                          ref.read(notesPageProvider.notifier).loadMore(),
                      child: const Text('Load more'),
                    ),
            ),
          );
        }

        final note = list[i];
        return ListTile(
          title: Text(note.title.isEmpty ? '(No title)' : note.title),
          subtitle: Text(note.content,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => _showNoteDialog(note: note),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: note.isPinned ? Colors.indigo : null,
                ),
                onPressed: () async {
                  await ref
                      .read(notesRepositoryProvider)
                      ?.setPinned(note.id, !note.isPinned);
                  await _refresh();
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  await ref.read(notesRepositoryProvider)?.deleteNote(id: note.id);
                  await _refresh();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}