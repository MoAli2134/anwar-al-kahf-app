import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';

/// The Surah screen: all 110 verses, Arabic + English. Tapping a verse
/// shows a small menu to choose what to see for THAT verse only:
/// Play audio, Meanings, Tafsir, Asbab, Commands/Prohibitions, I'rab.
/// Audio is verse-by-verse by Sheikh Mahmoud Ali Al-Banna with highlighting.
class SurahScreen extends StatefulWidget {
  final AppState state;
  final int? initialAyah;
  const SurahScreen({super.key, required this.state, this.initialAyah});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  int? _playingAyah;
  bool _isPlaying = false;
  bool _downloading = false;
  bool _downloaded = false;

  @override
  void initState() {
    super.initState();
    widget.state.audio.currentAyah.listen((n) {
      if (mounted) setState(() => _playingAyah = n);
    });
    widget.state.audio.isPlaying.listen((p) {
      if (mounted) setState(() => _isPlaying = p);
    });
    widget.state.audio.isFullSurahDownloaded.then((v) {
      if (mounted) setState(() => _downloaded = v);
    });
  }

  Future<void> _showAyahMenu(Verse v) async {
    final s = widget.state;
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '${s.t('ayah')} ${v.n}',
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.green,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  s.t('chooseForAyah'),
                  style: const TextStyle(fontFamily: 'Tajawal'),
                ),
              ),
              const SizedBox(height: 8),
              for (final entry in <(String, String, IconData)>[
                ('playAudio', 'audio', Icons.play_circle_filled),
                ('meanings', 'meanings', Icons.spellcheck),
                ('tafsir', 'tafsir', Icons.lightbulb),
                ('asbab', 'asbab', Icons.history_edu),
                ('commands', 'commands', Icons.rule),
                ('irab', 'irab', Icons.account_tree),
              ])
                ListTile(
                  key: Key('ayahMenu_${entry.$2}'),
                  leading: Icon(entry.$3, color: AppColors.green),
                  title: Text(
                    s.t(entry.$1),
                    style: const TextStyle(fontFamily: 'Tajawal'),
                  ),
                  onTap: () => Navigator.pop(ctx, entry.$2),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'audio') {
      await widget.state.audio.playAyah(v.n);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${s.t('ayah')} ${v.n} — ${s.t(choice)}',
          style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(child: _ayahDetailContent(v, choice)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.isArabic ? 'إغلاق' : 'Close'),
          ),
        ],
      ),
    );
  }

  Widget _ayahDetailContent(Verse v, String choice) {
    final s = widget.state;
    final isAr = s.isArabic;
    switch (choice) {
      case 'meanings':
        if (v.meanings.isEmpty) return Text(s.t('noMeanings'));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final m in v.meanings)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.word,
                        style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.green)),
                    Text(isAr ? m.ar : m.en,
                        style: const TextStyle(fontFamily: 'Tajawal')),
                  ],
                ),
              ),
          ],
        );
      case 'tafsir':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v.tafsirAr,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
            const SizedBox(height: 10),
            Text(v.tafsirEn,
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15)),
          ],
        );
      case 'asbab':
        return Text(s.t('noAsbab'),
            style: const TextStyle(fontFamily: 'Tajawal'));
      case 'commands':
        if (v.commands.isEmpty) return Text(s.t('noCommand'));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in v.commands)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• ${isAr ? c.ar : c.en}',
                    style: const TextStyle(fontFamily: 'Tajawal')),
              ),
          ],
        );
      case 'irab':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in v.irab)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.word,
                        style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.green)),
                    Text(isAr ? e.ar : e.en,
                        style: const TextStyle(fontFamily: 'Tajawal')),
                  ],
                ),
              ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final verses = s.verses;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('surah')),
        actions: [
          IconButton(
            key: const Key('downloadButton'),
            tooltip: s.t('download'),
            icon: Icon(
              _downloaded ? Icons.download_done : Icons.download,
              color: Colors.white,
            ),
            onPressed: _downloaded
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _downloading = true);
                    final ok =
                        await widget.state.audio.downloadFullSurah();
                    if (mounted) {
                      setState(() {
                        _downloading = false;
                        _downloaded = ok;
                      });
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? s.t('downloaded')
                              : (s.isArabic
                                  ? 'تعذر التحميل — تحقق من الإنترنت'
                                  : 'Download failed — check your connection')),
                        ),
                      );
                    }
                  },
          ),
          languageButton(s),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.green,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                Text(
                  s.t('tapHint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontFamily: 'Tajawal'),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // FittedBox: the label must never overflow on narrow
                    // screens (or with wide test fonts); it scales down.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ElevatedButton.icon(
                          key: const Key('playFullSurahButton'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.green,
                          ),
                          onPressed: () =>
                              widget.state.audio.playFullSurah(),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(s.t('playFullSurah'),
                              style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    if (_downloading)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: verses.isEmpty
                ? Center(child: Text(s.t('noResults')))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    itemCount: verses.length,
                    itemBuilder: (context, i) {
                      final v = verses[i];
                      final playing = _playingAyah == v.n;
                      return Card(
                        key: Key('verseCard_${v.n}'),
                        color: playing ? const Color(0xFFFFF3C4) : Colors.white,
                        child: InkWell(
                          onTap: () => _showAyahMenu(v),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                verseBadge(v.n),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        v.ar,
                                        textAlign: TextAlign.right,
                                        textDirection: TextDirection.rtl,
                                        style: const TextStyle(
                                          fontFamily: 'Amiri',
                                          fontSize: 21,
                                          height: 1.9,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        v.en,
                                        style: const TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            playing && _isPlaying
                                                ? Icons.volume_up
                                                : Icons.play_circle_outline,
                                            color: AppColors.green,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${s.t('ayah')} ${v.n}',
                                            style: const TextStyle(
                                              fontFamily: 'Tajawal',
                                              fontSize: 12,
                                              color: AppColors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_playingAyah != null) _playerBar(),
        ],
      ),
    );
  }

  Widget _playerBar() {
    final s = widget.state;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('playerPrev'),
            tooltip: s.t('previous'),
            icon: const Icon(Icons.skip_previous, color: Colors.white),
            onPressed: () => widget.state.audio.previous(),
          ),
          IconButton(
            key: const Key('playerPlayPause'),
            tooltip: _isPlaying ? s.t('pause') : s.t('resume'),
            icon: Icon(
              _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: AppColors.goldLight,
              size: 36,
            ),
            onPressed: () {
              if (_isPlaying) {
                widget.state.audio.pause();
              } else {
                widget.state.audio.resume();
              }
            },
          ),
          IconButton(
            key: const Key('playerNext'),
            tooltip: s.t('next'),
            icon: const Icon(Icons.skip_next, color: Colors.white),
            onPressed: () => widget.state.audio.next(),
          ),
          Expanded(
            child: Text(
              '${s.t('ayah')} $_playingAyah • ${s.t('reciter')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 13),
            ),
          ),
          IconButton(
            key: const Key('playerRepeat'),
            tooltip: s.t('repeat'),
            icon: Icon(
              Icons.repeat,
              color: widget.state.audio.repeatOne ? AppColors.goldLight : Colors.white54,
            ),
            onPressed: () async {
              await widget.state.audio.toggleRepeat();
              if (mounted) setState(() {});
            },
          ),
          PopupMenuButton<double>(
            key: const Key('playerSpeed'),
            tooltip: s.t('speed'),
            icon: const Icon(Icons.speed, color: Colors.white),
            onSelected: (v) => widget.state.audio.setSpeed(v),
            itemBuilder: (_) => [0.75, 1.0, 1.25, 1.5]
                .map((v) => PopupMenuItem(
                      value: v,
                      child: Text('${v}x',
                          style: const TextStyle(fontFamily: 'Tajawal')),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
