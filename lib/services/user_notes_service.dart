import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';

/// A user-added entry, stored locally on the device (offline).
/// [type] is one of: meaning, tafsir, command, irab, note.
class UserNote {
  final String id;
  final int verse; // 1-110
  final String type;
  final String ar;
  final String en;
  const UserNote({
    required this.id,
    required this.verse,
    required this.type,
    required this.ar,
    this.en = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'verse': verse,
        'type': type,
        'ar': ar,
        'en': en,
      };

  factory UserNote.fromJson(Map<String, dynamic> j) => UserNote(
        id: j['id'] as String,
        verse: j['verse'] as int,
        type: j['type'] as String,
        ar: j['ar'] as String,
        en: (j['en'] as String?) ?? '',
      );
}

/// Storage for user notes. Implementations: SharedPreferences (real app)
/// and an in-memory store (widget tests).
abstract class UserNotesStore extends ChangeNotifier {
  List<UserNote> get notes;
  Future<void> load();
  Future<void> add(UserNote note);
  Future<void> update(UserNote note);
  Future<void> remove(String id);

  List<UserNote> forVerse(int verse) =>
      notes.where((n) => n.verse == verse).toList();
  List<UserNote> forVerseAndType(int verse, String type) =>
      notes.where((n) => n.verse == verse && n.type == type).toList();

  /// v1.2.0 migration: Mohamed's eight additions are now baked into the
  /// commands data (see [mohamedBakedAdditions]), so the matching local
  /// user notes on his phone would show each addition twice. Remove
  /// local command notes that exactly match a baked-in addition (same
  /// verse + same Arabic text). Every other user note is untouched.
  /// Returns how many duplicates were removed. Safe to run every start:
  /// once the duplicates are gone it is a no-op.
  Future<int> dedupeBakedAdditions() async {
    final duplicates = notes
        .where((n) =>
            n.type == 'command' &&
            mohamedBakedAdditions[n.verse] == n.ar.trim())
        .toList();
    for (final note in duplicates) {
      await remove(note.id);
    }
    return duplicates.length;
  }
}

class SharedPrefsUserNotesStore extends UserNotesStore {
  static const String key = 'user_notes_v1';
  List<UserNote> _notes = [];
  bool _loaded = false;

  @override
  List<UserNote> get notes => List.unmodifiable(_notes);

  @override
  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        _notes = list
            .map((e) => UserNote.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notes = [];
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        key, jsonEncode(_notes.map((n) => n.toJson()).toList()));
  }

  @override
  Future<void> add(UserNote note) async {
    _notes = [..._notes, note];
    await _save();
    notifyListeners();
  }

  @override
  Future<void> update(UserNote note) async {
    _notes = _notes.map((n) => n.id == note.id ? note : n).toList();
    await _save();
    notifyListeners();
  }

  @override
  Future<void> remove(String id) async {
    _notes = _notes.where((n) => n.id != id).toList();
    await _save();
    notifyListeners();
  }
}

/// In-memory store for widget tests (no plugin needed). [seed] stands in
/// for entries already stored on the device (migration tests).
class InMemoryUserNotesStore extends UserNotesStore {
  List<UserNote> _notes;
  InMemoryUserNotesStore([List<UserNote> seed = const []])
      : _notes = List.of(seed);
  @override
  List<UserNote> get notes => List.unmodifiable(_notes);
  @override
  Future<void> load() async {}
  @override
  Future<void> add(UserNote note) async {
    _notes = [..._notes, note];
    notifyListeners();
  }

  @override
  Future<void> update(UserNote note) async {
    _notes = _notes.map((n) => n.id == note.id ? note : n).toList();
    notifyListeners();
  }

  @override
  Future<void> remove(String id) async {
    _notes = _notes.where((n) => n.id != id).toList();
    notifyListeners();
  }
}
