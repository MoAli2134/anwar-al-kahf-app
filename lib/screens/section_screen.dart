import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';
import '../widgets/add_note_dialog.dart';
import '../widgets/tafsir_viewer.dart';

enum SectionKind { meanings, tafsir, commands, irab }

/// Generic per-verse section screen, in the final approved order.
/// (v1.1.0: Asbab is a single surah-level story page, not a section.
/// Meanings and Commands list ONLY verses that have an entry — verses
/// with none are skipped entirely, with no placeholder text.)
class SectionScreen extends StatefulWidget {
  final AppState state;
  final SectionKind section;
  const SectionScreen({super.key, required this.state, required this.section});

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  String _query = '';

  /// Scroll targets per verse card, so a newly added entry (possibly
  /// for a verse that had no card before) can be scrolled into view.
  final Map<int, GlobalKey> _cardKeys = {};

  String get _key {
    switch (widget.section) {
      case SectionKind.meanings:
        return 'meanings';
      case SectionKind.tafsir:
        return 'tafsir';
      case SectionKind.commands:
        return 'commands';
      case SectionKind.irab:
        return 'irab';
    }
  }

  /// The note type this section accepts for user additions.
  String get _noteType {
    switch (widget.section) {
      case SectionKind.meanings:
        return 'meaning';
      case SectionKind.tafsir:
        return 'tafsir';
      case SectionKind.commands:
        return 'command';
      case SectionKind.irab:
        return 'irab';
    }
  }

  /// Verses shown in this section: only verses with content (built-in
  /// entries or the user's own entries). No empty placeholders.
  List<Verse> get _verses {
    final q = _query.trim().toLowerCase();
    final notes = widget.state.notes;
    bool hasContent(Verse v) {
      switch (widget.section) {
        case SectionKind.meanings:
          return v.meanings.isNotEmpty ||
              notes.forVerseAndType(v.n, 'meaning').isNotEmpty;
        case SectionKind.commands:
          return v.commands.isNotEmpty ||
              notes.forVerseAndType(v.n, 'command').isNotEmpty;
        case SectionKind.tafsir:
        case SectionKind.irab:
          return true;
      }
    }

    final all = widget.state.verses.where(hasContent).toList();
    if (q.isEmpty) return all;
    return all.where((v) {
      return v.ar.contains(_query.trim()) ||
          v.en.toLowerCase().contains(q) ||
          v.meanings.any((m) =>
              m.word.contains(_query.trim()) ||
              m.en.toLowerCase().contains(q) ||
              m.ar.contains(_query.trim()));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final isAr = s.isArabic;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t(_key)),
        actions: [languageButton(s)],
      ),
      // v1.2.1: a floating add button, always on screen while scrolling,
      // so Mohamed can add his own entry for ANY verse — including
      // verses with no card in this section (the dialog's verse picker
      // covers 1-110 and the type is pre-selected to this section).
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('sectionAddFab'),
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.green,
        icon: const Icon(Icons.add),
        label: Text(
          s.t('addEntry'),
          style: const TextStyle(
              fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
        ),
        onPressed: () async {
          final note = await showAddNoteDialog(
            context,
            s,
            verse: 1,
            pickVerse: true,
            type: _noteType,
          );
          if (note == null || !mounted) return;
          // Make the new entry findable: clear any search filter, then
          // scroll its card into view (it may have just appeared).
          if (_query.isNotEmpty) setState(() => _query = '');
          if (note.type != _noteType) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final ctx = _cardKeys[note.verse]?.currentContext;
            if (ctx != null) {
              Scrollable.ensureVisible(
                ctx,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                alignment: 0.1,
              );
            }
          });
        },
      ),
      // One scroll view for the whole screen (header + search + intro
      // card + all verse cards): the fixed header content alone can exceed
      // a short viewport in some languages, so a Column + Expanded
      // ListView overflows. shrinkWrap keeps all cards reachable.
      body: SingleChildScrollView(
        child: Column(
          children: [
            sectionHeader(context, s.t(_key), s.t('allVerses')),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                key: const Key('sectionSearchField'),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: widget.section == SectionKind.meanings
                      ? s.t('rootSearchHint')
                      : s.t('search'),
                  prefixIcon: const Icon(Icons.search, color: AppColors.green),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.gold),
                  ),
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              // Extra bottom padding so the floating add button never
              // covers the last card.
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: _verses.length,
              itemBuilder: (context, i) {
                final v = _verses[i];
                return KeyedSubtree(
                  key: _cardKeys.putIfAbsent(v.n, () => GlobalKey()),
                  child: Card(
                    key: Key('sectionVerse_${widget.section.name}_${v.n}'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              verseBadge(v.n),
                              const SizedBox(width: 8),
                              Text(
                                '${s.t('ayah')} ${v.n}',
                                style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.green,
                                ),
                              ),
                              const Spacer(),
                              // v1.2.0: add/edit on EVERY ayah card — opens
                              // the add dialog for this verse with the
                              // section's type pre-selected (command /
                              // prohibition or note, etc.). Multiple user
                              // entries per verse are supported; each stays
                              // editable/deletable on its own card below.
                              IconButton(
                                key: Key(
                                    'addToVerse_${widget.section.name}_${v.n}'),
                                tooltip: s.t('addNote'),
                                icon: const Icon(Icons.add_circle_outline,
                                    color: AppColors.gold, size: 26),
                                onPressed: () => showAddNoteDialog(
                                  context,
                                  s,
                                  verse: v.n,
                                  type: _noteType,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            v.ar,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                                fontFamily: 'ScheherazadeNew',
                                fontSize: 19,
                                height: 2.0),
                          ),
                          const SizedBox(height: 8),
                          _sectionBody(v, isAr, s),
                          // The user's own entries for this verse + section.
                          for (final note
                              in s.notes.forVerseAndType(v.n, _noteType))
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: userNoteCard(context, s, note),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionBody(Verse v, bool isAr, AppState s) {
    switch (widget.section) {
      case SectionKind.meanings:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final m in v.meanings)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 15,
                        color: AppColors.ink),
                    children: [
                      TextSpan(
                        text: '${m.word}: ',
                        style: const TextStyle(
                          fontFamily: 'ScheherazadeNew',
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                          color: AppColors.green,
                        ),
                      ),
                      TextSpan(text: isAr ? m.ar : m.en),
                      if (m.source.isNotEmpty)
                        TextSpan(
                          text: ' — ${m.source}',
                          style: const TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 12,
                              color: Colors.black54),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      case SectionKind.tafsir:
        return TafsirViewer(state: s, verse: v);
      case SectionKind.commands:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in v.commands)
              if (c.mine)
                // Mohamed's baked-in addition: coloured + labelled.
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: bakedAdditionCard(context, s, v.n, c.text(isAr)),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• ${c.text(isAr)}',
                      style:
                          const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
                ),
          ],
        );
      case SectionKind.irab:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in v.irab)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 15,
                        color: AppColors.ink),
                    children: [
                      TextSpan(
                        text: '${e.word}: ',
                        style: const TextStyle(
                          fontFamily: 'ScheherazadeNew',
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                          color: AppColors.green,
                        ),
                      ),
                      TextSpan(text: isAr ? e.ar : e.en),
                    ],
                  ),
                ),
              ),
          ],
        );
    }
  }
}
