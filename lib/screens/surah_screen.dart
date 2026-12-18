import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';
import '../widgets/add_note_dialog.dart';
import '../widgets/tafsir_viewer.dart';
import 'asbab_screen.dart';

/// A tap recognizer for one Mushaf verse that opens the ayah menu on BOTH
/// a short tap and a long-press. The long-press is detected with a timer
/// started on pointer-down: if the finger is still down after 450ms the
/// menu opens; if the finger lifts or drags (scroll) first, the timer is
/// cancelled, so scrolling the page never opens the menu.
class _VerseTapRecognizer extends TapGestureRecognizer {
  final VoidCallback onLongPressMenu;
  Timer? _timer;
  bool _longPressed = false;

  _VerseTapRecognizer({required this.onLongPressMenu}) {
    onTapDown = (_) {
      _longPressed = false;
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 450), () {
        _longPressed = true;
        onLongPressMenu();
      });
    };
    onTapUp = (_) => _timer?.cancel();
    onTapCancel = () => _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// True when the last tap was actually a long-press (already handled).
  bool get consumedByLongPress => _longPressed;
}

/// The Surah screen (v1.2.0): a full-page Mushaf view — pages 293-304
/// filling the whole screen like a printed mushaf, continuous Uthmani
/// text with ornate verse-end markers, surah/juz/hizb header and a
/// page-number footer, controls as a hideable overlay — plus the
/// verse-list view (toggle), a reciter picker, and the tap-ayah menu
/// (tap or long-press on any verse).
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
  bool _mushafMode = true;
  // v1.2.0 full-page mushaf: controls overlay the page and can be hidden
  // (tap the handle) so the page fills the whole screen like a printed
  // mushaf. Visible by default so every control stays discoverable.
  bool _controlsVisible = true;
  late int _page;
  late final PageController _pageController;
  final Map<int, _VerseTapRecognizer> _recognizers = {};

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAyah ?? 1;
    final verse =
        widget.state.verses.where((v) => v.n == initial).firstOrNull;
    _page = verse?.page ?? 293;
    _pageController = PageController(initialPage: _page - 293);
    widget.state.audio.currentAyah.listen((n) {
      if (mounted) setState(() => _playingAyah = n);
    });
    widget.state.audio.isPlaying.listen((p) {
      if (mounted) setState(() => _isPlaying = p);
    });
    widget.state.audio.reciterChanged.listen((_) {
      if (mounted) _refreshDownloaded();
    });
    _refreshDownloaded();
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final r in _recognizers.values) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _refreshDownloaded() async {
    final v = await widget.state.audio.isFullSurahDownloaded;
    if (mounted) setState(() => _downloaded = v);
  }

  Future<void> _onDownloadPressed() async {
    final s = widget.state;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloading = true);
    final ok = await widget.state.audio.downloadFullSurah();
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
  }

  _VerseTapRecognizer _recognizerFor(Verse v) {
    return _recognizers.putIfAbsent(v.n, () {
      final rec = _VerseTapRecognizer(
        onLongPressMenu: () => _showAyahMenu(v),
      );
      rec.onTap = () {
        if (!rec.consumedByLongPress) _showAyahMenu(v);
      };
      return rec;
    });
  }

  void _goToPage(int page) {
    if (page < 293 || page > 304) return;
    _pageController.animateToPage(
      page - 293,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showAyahMenu(Verse v) async {
    final s = widget.state;
    final reciter = s.audio.reciter;
    final userNotes = s.notes.forVerse(v.n);
    bool hasType(String type) =>
        userNotes.any((n) => n.type == type);
    final entries = <(String, String, IconData)>[
      (
        reciter.hasPerAyah ? 'playAudio' : 'playFullSurah',
        'audio',
        Icons.play_circle_filled
      ),
      if (v.meanings.isNotEmpty || hasType('meaning'))
        ('meanings', 'meanings', Icons.spellcheck),
      ('tafsir', 'tafsir', Icons.lightbulb),
      ('asbab', 'asbab', Icons.history_edu),
      if (v.commands.isNotEmpty || hasType('command'))
        ('commands', 'commands', Icons.rule),
      ('irab', 'irab', Icons.account_tree),
      ('addNote', 'add', Icons.add_circle_outline),
    ];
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
              for (final entry in entries)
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
    if (choice == 'asbab') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AsbabScreen(state: s)),
      );
      return;
    }
    if (choice == 'add') {
      await showAddNoteDialog(context, s, verse: v.n);
      return;
    }
    const typeForChoice = {
      'meanings': 'meaning',
      'tafsir': 'tafsir',
      'commands': 'command',
      'irab': 'irab',
    };
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${s.t('ayah')} ${v.n} — ${s.t(choice)}',
          style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(child: _ayahDetailContent(v, choice)),
        actions: [
          // v1.2.0: add his own entry for this verse from here too,
          // with this section's type pre-selected.
          TextButton.icon(
            key: const Key('ayahDetailAddButton'),
            icon: const Icon(Icons.add_circle_outline, color: AppColors.gold),
            label: Text(s.t('addNote'),
                style: const TextStyle(fontFamily: 'Tajawal')),
            onPressed: () async {
              Navigator.pop(ctx);
              await showAddNoteDialog(context, s,
                  verse: v.n, type: typeForChoice[choice] ?? 'note');
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('close')),
          ),
        ],
      ),
    );
  }

  Widget _ayahDetailContent(Verse v, String choice) {
    final s = widget.state;
    final isAr = s.isArabic;
    final userNotes = s.notes.forVerse(v.n);
    Widget userNotesFor(String type) {
      final list = userNotes.where((n) => n.type == type).toList();
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final n in list)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: userNoteCard(context, s, n),
            ),
        ],
      );
    }

    switch (choice) {
      case 'meanings':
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
                    if (m.source.isNotEmpty)
                      Text(m.source,
                          style: const TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 12,
                              color: Colors.black54)),
                  ],
                ),
              ),
            userNotesFor('meaning'),
          ],
        );
      case 'tafsir':
        return TafsirViewer(state: s, verse: v);
      case 'commands':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in v.commands)
              if (c.mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: bakedAdditionCard(context, s, v.n, c.text(isAr)),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('• ${c.text(isAr)}',
                      style: const TextStyle(fontFamily: 'Tajawal')),
                ),
            userNotesFor('command'),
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
            userNotesFor('irab'),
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
    // v1.2.0: the mushaf view is a full page, edge to edge, with the
    // controls as a hideable overlay (see _mushafScaffold).
    if (_mushafMode && verses.isNotEmpty) {
      return _mushafScaffold(s, verses);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('surah')),
        actions: [
          IconButton(
            key: const Key('mushafToggleButton'),
            tooltip: _mushafMode ? s.t('listView') : s.t('mushafView'),
            icon: Icon(_mushafMode ? Icons.list : Icons.auto_stories,
                color: Colors.white),
            onPressed: () => setState(() => _mushafMode = !_mushafMode),
          ),
          IconButton(
            key: const Key('downloadButton'),
            tooltip: s.t('download'),
            icon: Icon(
              _downloaded ? Icons.download_done : Icons.download,
              color: Colors.white,
            ),
            onPressed: _downloaded ? null : _onDownloadPressed,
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
                const SizedBox(height: 8),
                // Reciter picker.
                PopupMenuButton<String>(
                  key: const Key('reciterPickerButton'),
                  tooltip: s.t('chooseReciter'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person, color: AppColors.goldLight, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.isArabic
                              ? s.audio.reciter.nameAr
                              : s.audio.reciter.nameEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontFamily: 'Tajawal'),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.white),
                    ],
                  ),
                  onSelected: (id) {
                    final r = reciters.firstWhere((e) => e.id == id);
                    s.setReciter(r);
                    _refreshDownloaded();
                  },
                  itemBuilder: (_) => reciters
                      .map((r) => PopupMenuItem<String>(
                            key: Key('reciter_${r.id}'),
                            value: r.id,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.isArabic ? r.nameAr : r.nameEn,
                                    style: const TextStyle(fontFamily: 'Tajawal')),
                                if (!r.hasPerAyah)
                                  Text(s.t('fullSurahOnly'),
                                      style: const TextStyle(
                                          fontFamily: 'Tajawal', fontSize: 12)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: verses.isEmpty
                ? Center(child: Text(s.t('noResults')))
                : _verseList(verses),
          ),
          if (_playingAyah != null) _playerBar(),
        ],
      ),
    );
  }

  /// Full-page mushaf (v1.2.0): the page fills the whole screen, cream
  /// edge to edge, like a printed mushaf page. The controls (back, play
  /// full surah, reciter picker, download, list-view toggle, language,
  /// page navigation) overlay the page and can be hidden with the handle
  /// at the top, so nothing eats page space. Swipe turns pages 293-304;
  /// tap/long-press on a verse still opens the ayah menu; the playing
  /// verse stays highlighted and the player bar stays reachable.
  Widget _mushafScaffold(AppState s, List<Verse> verses) {
    final topInset = _controlsVisible ? 124.0 : 12.0;
    final bottomInset = (_controlsVisible ? 58.0 : 10.0) +
        (_playingAyah != null ? 66.0 : 0.0);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          PageView.builder(
            key: const Key('mushafPageView'),
            controller: _pageController,
            itemCount: 12,
            onPageChanged: (i) => setState(() => _page = 293 + i),
            itemBuilder: (context, i) {
              final page = 293 + i;
              final pageVerses =
                  verses.where((v) => v.page == page).toList();
              return _mushafPage(page, pageVerses, topInset, bottomInset);
            },
          ),
          if (_controlsVisible)
            Positioned(top: 0, left: 0, right: 0, child: _mushafTopBar(s))
          else
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Center(child: _controlsHandle(s)),
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_controlsVisible) _pageNavBar(s),
                if (_playingAyah != null) _playerBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Slim overlay control bar for the full-page mushaf.
  Widget _mushafTopBar(AppState s) {
    return Container(
      color: AppColors.green.withOpacity(0.97),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('mushafBackButton'),
                  tooltip: s.isArabic ? 'رجوع' : 'Back',
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    s.t('surah'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('downloadButton'),
                  tooltip: s.t('download'),
                  icon: Icon(
                    _downloaded ? Icons.download_done : Icons.download,
                    color: Colors.white,
                  ),
                  onPressed: _downloaded ? null : _onDownloadPressed,
                ),
                IconButton(
                  key: const Key('mushafToggleButton'),
                  tooltip: s.t('listView'),
                  icon: const Icon(Icons.list, color: Colors.white),
                  onPressed: () => setState(() => _mushafMode = false),
                ),
                languageButton(s),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
              child: Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ElevatedButton.icon(
                        key: const Key('playFullSurahButton'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.green,
                        ),
                        onPressed: () => widget.state.audio.playFullSurah(),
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
                        child: CircularProgressIndicator(
                            color: AppColors.gold, strokeWidth: 2),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Expanded(child: _reciterPicker(s)),
                  IconButton(
                    key: const Key('mushafControlsToggle'),
                    tooltip: s.t('hideControls'),
                    icon: const Icon(Icons.expand_less, color: Colors.white),
                    onPressed: () =>
                        setState(() => _controlsVisible = false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Small handle at the top of the page that brings the controls back.
  Widget _controlsHandle(AppState s) {
    return Tooltip(
      message: s.t('showControls'),
      child: Material(
        color: AppColors.green.withOpacity(0.85),
        borderRadius:
            const BorderRadius.vertical(bottom: Radius.circular(14)),
        child: InkWell(
          key: const Key('mushafControlsToggle'),
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(14)),
          onTap: () => setState(() => _controlsVisible = true),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            child: Icon(Icons.expand_more, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  /// Reciter picker (shared by the mushaf overlay; the list view keeps
  /// its own copy in its header — only one mode is ever mounted).
  Widget _reciterPicker(AppState s) {
    return PopupMenuButton<String>(
      key: const Key('reciterPickerButton'),
      tooltip: s.t('chooseReciter'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person, color: AppColors.goldLight, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              s.isArabic ? s.audio.reciter.nameAr : s.audio.reciter.nameEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontFamily: 'Tajawal'),
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white),
        ],
      ),
      onSelected: (id) {
        final r = reciters.firstWhere((e) => e.id == id);
        s.setReciter(r);
        _refreshDownloaded();
      },
      itemBuilder: (_) => reciters
          .map((r) => PopupMenuItem<String>(
                key: Key('reciter_${r.id}'),
                value: r.id,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.isArabic ? r.nameAr : r.nameEn,
                        style: const TextStyle(fontFamily: 'Tajawal')),
                    if (!r.hasPerAyah)
                      Text(s.t('fullSurahOnly'),
                          style: const TextStyle(
                              fontFamily: 'Tajawal', fontSize: 12)),
                  ],
                ),
              ))
          .toList(),
    );
  }

  /// Page navigation bar (previous / page picker / next), overlaid at
  /// the bottom of the full-page mushaf when controls are visible.
  Widget _pageNavBar(AppState s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: AppColors.green.withOpacity(0.97),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              key: const Key('mushafPrevButton'),
              tooltip: s.t('previous'),
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              onPressed: _page > 293 ? () => _goToPage(_page - 1) : null,
            ),
            Flexible(
              child: PopupMenuButton<int>(
                key: const Key('mushafPagePicker'),
                tooltip: s.t('goToPage'),
                onSelected: _goToPage,
                itemBuilder: (_) => List.generate(
                  12,
                  (i) => PopupMenuItem<int>(
                    value: 293 + i,
                    child: Text('${s.t('page')} ${arabicIndic(293 + i)}'),
                  ),
                ),
                child: Text(
                  '${s.t('page')} ${arabicIndic(_page)}',
                  style: const TextStyle(
                      color: Colors.white, fontFamily: 'Tajawal'),
                ),
              ),
            ),
            IconButton(
              key: const Key('mushafNextButton'),
              tooltip: s.t('next'),
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              onPressed: _page < 304 ? () => _goToPage(_page + 1) : null,
            ),
          ],
        ),
      ),
    );
  }

  /// One full Mushaf page: cream edge to edge, ornate header (surah
  /// name, juz, hizb), large justified Uthmani text with verse-end
  /// markers, and the page number as a footer like a printed mushaf.
  /// The page background stays cream in every theme.
  Widget _mushafPage(int page, List<Verse> pageVerses, double topInset,
      double bottomInset) {
    final s = widget.state;
    final (juz, hizb) = mushafJuzHizb(page);
    return Container(
      color: AppColors.cream,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
          child: Column(
            children: [
              // Ornate header: Surah name, Juz / Hizb.
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  border: Border.all(color: AppColors.gold, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      s.isArabic ? 'سُورَةُ الكَهۡفِ' : 'Surah Al-Kahf',
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.t('juz$juz')} | ${s.t('hizb$hizb')}',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (page == 293)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 26,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  child: RichText(
                    key: Key('mushafPage_$page'),
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 25,
                        height: 2.05,
                        color: AppColors.ink,
                      ),
                      children: [
                        for (final v in pageVerses) ...[
                          TextSpan(
                            text: '${v.ar.trim()} ',
                            style: TextStyle(
                              backgroundColor: _playingAyah == v.n
                                  ? const Color(0xFFFFF3C4)
                                  : null,
                            ),
                            recognizer: _recognizerFor(v),
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () => _showAyahMenu(v),
                              onLongPress: () => _showAyahMenu(v),
                              child: Container(
                                key: Key('verseMarker_${v.n}'),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.gold, width: 1.5),
                                  color: AppColors.gold.withOpacity(0.15),
                                ),
                                child: Text(
                                  arabicIndic(v.n),
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 14,
                                    height: 1.0,
                                    color: AppColors.green,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: ' '),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Page-number footer, like a printed mushaf.
              Row(
                key: Key('mushafPageFooter_$page'),
                children: [
                  const Expanded(
                      child: Divider(color: AppColors.gold, thickness: 1)),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.gold, width: 1.2),
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.gold.withOpacity(0.12),
                    ),
                    child: Text(
                      arabicIndic(page),
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        height: 1.1,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                  const Expanded(
                      child: Divider(color: AppColors.gold, thickness: 1)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Verse-list view (v1.0.0 layout, kept reachable via the toggle).
  Widget _verseList(List<Verse> verses) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: verses.length,
      itemBuilder: (context, i) {
        final v = verses[i];
        final playing = _playingAyah == v.n;
        return Card(
          key: Key('verseCard_${v.n}'),
          color: playing ? const Color(0xFFFFF3C4) : null,
          child: InkWell(
            onTap: () => _showAyahMenu(v),
            onLongPress: () => _showAyahMenu(v),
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
                              '${widget.state.t('ayah')} ${v.n}',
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
    );
  }

  Widget _playerBar() {
    final s = widget.state;
    final fullMode = s.audio.isFullSurahMode;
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
            onPressed: fullMode ? null : () => widget.state.audio.previous(),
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
            onPressed: fullMode ? null : () => widget.state.audio.next(),
          ),
          Expanded(
            child: Text(
              fullMode
                  ? '${s.t('playFullSurah')} • ${s.isArabic ? s.audio.reciter.nameAr : s.audio.reciter.nameEn}'
                  : '${s.t('ayah')} $_playingAyah • ${s.isArabic ? s.audio.reciter.nameAr : s.audio.reciter.nameEn}',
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
