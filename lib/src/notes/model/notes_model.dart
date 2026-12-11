import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.isPinned=false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime? createdAt;

  factory Note.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Note(
      id: doc.id,
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      isPinned: data['isPinned'] as bool,
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  // Handles Timestamp, DateTime, or null safely
  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}