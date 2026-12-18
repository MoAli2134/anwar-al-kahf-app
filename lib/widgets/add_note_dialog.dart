import 'package:flutter/material.dart';
import '../app.dart';
import '../services/user_notes_service.dart';

/// Dialog to add (or edit) a user entry for a verse. The entry is always
/// the user's own addition — it is shown labelled "من إضافتي / My addition"
/// and never presented as tafsir or as Quran/Sunnah.
class AddNoteDialog extends StatefulWidget {
  final AppState state;
  final int initialVerse;
  final bool pickVerse;
  final String initialType;
  final UserNote? existing;
  const AddNoteDialog({
    super.key,
    required this.state,
    required this.initialVerse,
    this.pickVerse = false,
    this.initialType = 'note',
    this.existing,
  });

  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}

const _types = ['meaning', 'tafsir', 'command', 'irab', 'note'];

String _typeKey(String type) {
  switch (type) {
    case 'meaning':
      return 'typeMeaning';
    case 'tafsir':
      return 'typeTafsir';
    case 'command':
      return 'typeCommand';
    case 'irab':
      return 'typeIrab';
    default:
      return 'typeNote';
  }
}

class _AddNoteDialogState extends State<AddNoteDialog> {
  late int _verse;
  late String _type;
  late final TextEditingController _word;
  late final TextEditingController _ar;
  late final TextEditingController _en;

  @override
  void initState() {
    super.initState();
    _verse = widget.existing?.verse ?? widget.initialVerse;
    _type = widget.existing?.type ?? widget.initialType;
    _word = TextEditingController(text: '');
    _ar = TextEditingController(text: widget.existing?.ar ?? '');
    _en = TextEditingController(text: widget.existing?.en ?? '');
  }

  @override
  void dispose() {
    _word.dispose();
    _ar.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(s.t(isEditing ? 'edit' : 'addNote'),
          style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.pickVerse)
              DropdownButtonFormField<int>(
                key: const Key('noteVersePicker'),
                value: _verse,
                decoration: InputDecoration(labelText: s.t('pickVerse')),
                items: List.generate(
                  110,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${s.t('ayah')} ${i + 1}'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _verse = v);
                },
              ),
            if (widget.pickVerse) const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('noteTypePicker'),
              value: _type,
              decoration: InputDecoration(labelText: s.t('noteType')),
              items: _types
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(s.t(_typeKey(t))),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            const SizedBox(height: 12),
            if (_type == 'meaning')
              TextField(
                key: const Key('noteWordField'),
                controller: _word,
                decoration: InputDecoration(
                  labelText: s.t('noteWord'),
                  border: const OutlineInputBorder(),
                ),
              ),
            if (_type == 'meaning') const SizedBox(height: 12),
            TextField(
              key: const Key('noteArField'),
              controller: _ar,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: s.t('noteTextAr'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('noteEnField'),
              controller: _en,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.t('noteTextEn'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                myAdditionBadge(context, s),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.isArabic
                        ? 'ستُحفظ هذه الإضافة على جهازك فقط.'
                        : 'This addition is saved on your device only.',
                    style: const TextStyle(fontFamily: 'Tajawal', fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.t('cancel')),
        ),
        ElevatedButton(
          key: const Key('noteSaveButton'),
          onPressed: () {
            final ar = _ar.text.trim();
            if (ar.isEmpty) return;
            final en = _en.text.trim();
            final textAr =
                _type == 'meaning' && _word.text.trim().isNotEmpty
                    ? '${_word.text.trim()}: $ar'
                    : ar;
            final note = UserNote(
              // Microseconds keep ids unique when several entries are
              // added to the same verse in quick succession.
              id: widget.existing?.id ??
                  DateTime.now().microsecondsSinceEpoch.toString(),
              verse: _verse,
              type: _type,
              ar: textAr,
              en: en,
            );
            Navigator.pop(context, note);
          },
          child: Text(s.t('save')),
        ),
      ],
    );
  }
}

/// Shows the dialog and saves the result into the notes store.
Future<void> showAddNoteDialog(
  BuildContext context,
  AppState state, {
  required int verse,
  bool pickVerse = false,
  String type = 'note',
  UserNote? existing,
}) async {
  final note = await showDialog<UserNote>(
    context: context,
    builder: (_) => AddNoteDialog(
      state: state,
      initialVerse: verse,
      pickVerse: pickVerse,
      initialType: type,
      existing: existing,
    ),
  );
  if (note == null) return;
  if (existing != null) {
    await state.notes.update(note);
  } else {
    await state.notes.add(note);
  }
}

/// A user-added entry card with edit / delete actions. Coloured like the
/// baked-in additions, readable in every theme.
Widget userNoteCard(
  BuildContext context,
  AppState s,
  UserNote note,
) {
  final textColor = additionTextColor(context);
  return Card(
    color: additionTint(context),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              myAdditionBadge(context, s),
              const Spacer(),
              IconButton(
                key: Key('editNote_${note.id}'),
                tooltip: s.t('edit'),
                icon: Icon(Icons.edit, size: 20, color: textColor),
                onPressed: () => showAddNoteDialog(
                  context,
                  s,
                  verse: note.verse,
                  type: note.type,
                  existing: note,
                ),
              ),
              IconButton(
                key: Key('deleteNote_${note.id}'),
                tooltip: s.t('delete'),
                icon: Icon(Icons.delete, size: 20, color: textColor),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(s.t('delete')),
                      content: Text(s.t('deleteConfirm')),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(s.t('cancel')),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(s.t('delete')),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) await s.notes.remove(note.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(note.ar,
              style: TextStyle(
                  fontFamily: 'Tajawal', fontSize: 15, color: textColor)),
          if (note.en.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(note.en,
                style: TextStyle(
                    fontFamily: 'Tajawal', fontSize: 14, color: textColor)),
          ],
        ],
      ),
    ),
  );
}
