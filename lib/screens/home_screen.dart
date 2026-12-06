import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';
import '../screens/asbab_screen.dart';
import '../screens/settings_screen.dart';
import 'section_screen.dart';
import 'surah_screen.dart';
import 'text_screens.dart';

/// Main menu in the final approved order:
/// Intro, Surah + audio, Asbab, Meanings, Tafsir, Commands/Prohibitions,
/// I'rab, Conclusion — plus Sources and Settings.
/// (v1.1.0: Notes & Corrections deleted entirely.)
class HomeScreen extends StatefulWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  List<Verse> get _matches {
    final q = _query.trim();
    if (q.isEmpty) return const [];
    return widget.state.verses.where((v) {
      return v.ar.contains(q) ||
          v.en.toLowerCase().contains(q.toLowerCase()) ||
          v.meanings.any((m) =>
              m.word.contains(q) ||
              m.en.toLowerCase().contains(q.toLowerCase()));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final items = <_MenuItem>[
      _MenuItem('intro', Icons.menu_book, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TextScreen(state: s, kind: TextKind.intro)));
      }),
      _MenuItem('surah', Icons.auto_stories, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SurahScreen(state: s)));
      }),
      _MenuItem('asbab', Icons.history_edu, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => AsbabScreen(state: s)));
      }),
      _MenuItem('meanings', Icons.spellcheck, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SectionScreen(state: s, section: SectionKind.meanings)));
      }),
      _MenuItem('tafsir', Icons.lightbulb, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SectionScreen(state: s, section: SectionKind.tafsir)));
      }),
      _MenuItem('commands', Icons.rule, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SectionScreen(state: s, section: SectionKind.commands)));
      }),
      _MenuItem('irab', Icons.account_tree, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SectionScreen(state: s, section: SectionKind.irab)));
      }),
      _MenuItem('conclusion', Icons.flag, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TextScreen(state: s, kind: TextKind.conclusion)));
      }),
      _MenuItem('sources', Icons.source, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TextScreen(state: s, kind: TextKind.sources)));
      }),
      _MenuItem('settings', Icons.settings, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(state: s)));
      }),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('appTitle')),
        actions: [languageButton(s)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              s.t('appSubtitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 16,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('searchField'),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: s.t('search'),
                prefixIcon: const Icon(Icons.search, color: AppColors.green),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.gold),
                ),
              ),
            ),
            if (_query.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              if (_matches.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(s.t('noResults')),
                )
              else
                ..._matches.map((v) => Card(
                      child: ListTile(
                        leading: verseBadge(v.n),
                        title: Text(
                          v.ar,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontFamily: 'Amiri', fontSize: 17),
                        ),
                        subtitle: Text(
                          v.en,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahScreen(state: s, initialAyah: v.n),
                            ),
                          );
                        },
                      ),
                    )),
            ],
            const SizedBox(height: 12),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.green,
                      child: Icon(item.icon, color: AppColors.goldLight, size: 22),
                    ),
                    title: Text(
                      s.t(item.key),
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.gold),
                    onTap: item.onTap,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                s.t('reciter'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 13, color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final String key;
  final IconData icon;
  final VoidCallback onTap;
  _MenuItem(this.key, this.icon, this.onTap);
}
