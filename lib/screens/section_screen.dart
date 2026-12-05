import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';

enum SectionKind { asbab, meanings, tafsir, commands, irab }

/// Generic per-verse section screen, in the final approved order.
/// Asbab: intro on the authenticity rule, then every verse states
/// "No authentic specific report is established" (never inventing one).
class SectionScreen extends StatefulWidget {
  final AppState state;
  final SectionKind section;
  const SectionScreen({super.key, required this.state, required this.section});

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  String _query = '';

  String get _key {
    switch (widget.section) {
      case SectionKind.asbab:
        return 'asbab';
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

  List<Verse> get _verses {
    final q = _query.trim().toLowerCase();
    final all = widget.state.verses;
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
      // One scroll view for the whole screen (header + search + intro
      // card + all verse cards): the fixed header content alone can exceed
      // a short viewport in some languages, so a Column + Expanded
      // ListView overflows. shrinkWrap keeps all 110 cards reachable.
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
            if (widget.section == SectionKind.asbab)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      s.t('asbabIntro'),
                      style:
                          const TextStyle(fontFamily: 'Tajawal', fontSize: 14),
                    ),
                  ),
                ),
              ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: _verses.length,
              itemBuilder: (context, i) {
                final v = _verses[i];
                return Card(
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
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          v.ar,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                              fontFamily: 'Amiri', fontSize: 19, height: 1.9),
                        ),
                        const SizedBox(height: 8),
                        _sectionBody(v, isAr, s),
                      ],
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
      case SectionKind.asbab:
        return Text(s.t('noAsbab'), style: const TextStyle(fontFamily: 'Tajawal'));
      case SectionKind.meanings:
        if (v.meanings.isEmpty) {
          return Text(s.t('noMeanings'), style: const TextStyle(fontFamily: 'Tajawal'));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final m in v.meanings)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, color: AppColors.ink),
                    children: [
                      TextSpan(
                        text: '${m.word}: ',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: AppColors.green,
                        ),
                      ),
                      TextSpan(text: isAr ? m.ar : m.en),
                    ],
                  ),
                ),
              ),
          ],
        );
      case SectionKind.tafsir:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v.tafsirAr,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
            const SizedBox(height: 8),
            Text(v.tafsirEn,
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
          ],
        );
      case SectionKind.commands:
        if (v.commands.isEmpty) {
          return Text(s.t('noCommand'), style: const TextStyle(fontFamily: 'Tajawal'));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in v.commands)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ${isAr ? c.ar : c.en}',
                    style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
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
                    style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, color: AppColors.ink),
                    children: [
                      TextSpan(
                        text: '${e.word}: ',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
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
