import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';
import '../widgets/add_note_dialog.dart';
import '../widgets/mushaf_ornaments.dart';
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

/// The Surah screen (v1.2.1): a full-page Mushaf view — pages 293-304
/// each fitting the whole screen exactly like a printed mushaf page
/// (auto-fitted text, no scrolling), continuous Uthmani text with
/// ornate verse-end markers, surah/juz/hizb header cartouche and a
/// centred page-number footer. Controls start hidden (clean page);
/// tapping an empty area of the page or the small floating icon shows
/// them. Plus the verse-list view (toggle), a reciter picker, and the
/// tap-ayah menu (tap or long-press on any verse).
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
  // v1.2.1: controls start HIDDEN so the page is clean like the printed
  // mushaf picture Mohamed sent. Tapping an empty area of the page (or
  // the small floating icon) shows them; tapping empty area again (or
  // the hide chevron) hides them.
  bool _controlsVisible = false;
  // Empty-area tap detection (v1.2.1): a Listener sees every pointer
  // event without competing in the gesture arena, so verse taps,
  // long-presses, swipes and control buttons keep working. A quick,
  // still tap that did not open the ayah menu or hit a control toggles
  // the controls after a short delay (cancelled if the menu opens).
  Offset? _downPos;
  DateTime? _downTime;
  Timer? _toggleTimer;
  bool _suppressToggle = false;
  late int _page;
  late final PageController _pageController;
  final Map<int, _VerseTapRecognizer> _recognizers = {};

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAyah ?? 1;
    final verse = widget.state.verses.where((v) => v.n == initial).firstOrNull;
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
    _toggleTimer?.cancel();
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
    _toggleTimer?.cancel();
    _suppressToggle = true;
    final s = widget.state;
    final reciter = s.audio.reciter;
    final userNotes = s.notes.forVerse(v.n);
    bool hasType(String type) => userNotes.any((n) => n.type == type);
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
          style: const TextStyle(
              fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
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
                            fontFamily: 'ScheherazadeNew',
                            fontWeight: FontWeight.w600,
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
                            fontFamily: 'ScheherazadeNew',
                            fontWeight: FontWeight.w600,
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
    // v1.2.1: the mushaf view is a full page, edge to edge, fitted to
    // the screen with no scrolling; controls overlay it only when shown
    // (see _mushafScaffold).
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
                  style: const TextStyle(
                      color: Colors.white70, fontFamily: 'Tajawal'),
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
                      const Icon(Icons.person,
                          color: AppColors.goldLight, size: 18),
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
                                    style:
                                        const TextStyle(fontFamily: 'Tajawal')),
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

  /// Full-page mushaf (v1.2.1): each page fits the whole screen exactly
  /// like a printed mushaf page — no scrolling right or down. Controls
  /// (back, play full surah, reciter picker, download, add addition,
  /// list-view toggle, language, page navigation) start hidden and
  /// overlay the page when shown via an empty-area tap or the floating
  /// icon. Swipe turns pages 293-304; tap/long-press on a verse still
  /// opens the ayah menu; the playing verse stays highlighted and the
  /// player bar overlays at the bottom while playing.
  Widget _mushafScaffold(AppState s, List<Verse> verses) {
    return Scaffold(
      backgroundColor: MushafColors.cream,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          _downPos = e.position;
          _downTime = DateTime.now();
        },
        onPointerUp: (e) {
          final down = _downPos;
          final t = _downTime;
          _downPos = null;
          _downTime = null;
          final suppressed = _suppressToggle;
          _suppressToggle = false;
          if (down == null || t == null || suppressed) return;
          if ((e.position - down).distance > 18) return; // swipe/drag
          if (DateTime.now().difference(t) >
              const Duration(milliseconds: 350)) {
            return; // long-press
          }
          _toggleTimer?.cancel();
          _toggleTimer = Timer(const Duration(milliseconds: 60), () {
            if (mounted) {
              setState(() => _controlsVisible = !_controlsVisible);
            }
          });
        },
        onPointerCancel: (_) {
          _downPos = null;
          _downTime = null;
          _suppressToggle = false;
        },
        child: Stack(
          children: [
            PageView.builder(
              key: const Key('mushafPageView'),
              controller: _pageController,
              itemCount: 12,
              onPageChanged: (i) => setState(() => _page = 293 + i),
              itemBuilder: (context, i) {
                final page = 293 + i;
                final pageVerses = verses.where((v) => v.page == page).toList();
                return _mushafPage(page, pageVerses);
              },
            ),
            if (_controlsVisible)
              Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _noToggle(_mushafTopBar(s))),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _noToggle(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_controlsVisible) _pageNavBar(s),
                    if (_playingAyah != null) _playerBar(),
                  ],
                ),
              ),
            ),
            if (!_controlsVisible)
              PositionedDirectional(
                end: 14,
                bottom: _playingAyah != null ? 86 : 16,
                child: _noToggle(_controlsFab(s)),
              ),
          ],
        ),
      ),
    );
  }

  /// Marks a control surface: taps starting here never toggle the
  /// controls (they are for the buttons themselves).
  Widget _noToggle(Widget child) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _suppressToggle = true,
      child: child,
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
                  // v1.2.1: add his own addition for any verse straight
                  // from the page (verse picker covers 1-110).
                  IconButton(
                    key: const Key('mushafAddButton'),
                    tooltip: s.t('addNote'),
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppColors.goldLight),
                    onPressed: () {
                      final firstOnPage =
                          s.verses.where((v) => v.page == _page).firstOrNull;
                      showAddNoteDialog(
                        context,
                        s,
                        verse: firstOnPage?.n ?? 1,
                        pickVerse: true,
                        type: 'note',
                      );
                    },
                  ),
                  IconButton(
                    key: const Key('mushafControlsToggle'),
                    tooltip: s.t('hideControls'),
                    icon: const Icon(Icons.expand_less, color: Colors.white),
                    onPressed: () => setState(() => _controlsVisible = false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Small floating icon that opens the controls (v1.2.1). Shown only
  /// while the controls are hidden; tapping an empty area of the page
  /// does the same. Kept small and cream/gold (v1.2.2) so the page
  /// still looks like the printed-mushaf reference picture.
  Widget _controlsFab(AppState s) {
    return Tooltip(
      message: s.t('showControls'),
      child: Material(
        color: MushafColors.cream.withOpacity(0.92),
        shape: const CircleBorder(
          side: BorderSide(color: MushafColors.goldLine, width: 1.2),
        ),
        elevation: 2,
        child: InkWell(
          key: const Key('mushafControlsFab'),
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _controlsVisible = true),
          child: const SizedBox(
            width: 38,
            height: 38,
            child: Icon(Icons.expand_less,
                color: MushafColors.numberInk, size: 22),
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
              style:
                  const TextStyle(color: Colors.white, fontFamily: 'Tajawal'),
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

  /// One full Mushaf page (v1.2.2): matched element by element to the
  /// printed-mushaf reference picture Mohamed sent — warm cream page,
  /// header cartouche with floral ornament ends (juz/hizb on the
  /// right, surah name on the left), justified Scheherazade text
  /// filling the page height with floral medallion verse markers, and
  /// the page number centred in an ornate footer frame. The whole
  /// page fits the screen exactly — no scrolling right or down.
  /// Tapping an empty area toggles the controls; tapping/long-pressing
  /// a verse opens its menu. The page stays cream in every theme.
  Widget _mushafPage(int page, List<Verse> pageVerses) {
    final s = widget.state;
    final scaler = MediaQuery.textScalerOf(context);
    const headerH = 46.0;
    const footerH = 38.0;
    const bismillahH = 44.0;
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: MushafColors.cream)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textHeight = constraints.maxHeight -
                    headerH -
                    10 -
                    (page == 293 ? bismillahH + 6 : 0) -
                    10 -
                    footerH;
                final layout = _fitLayout(
                    page, pageVerses, constraints.maxWidth, textHeight, scaler);
                return Column(
                  children: [
                    _headerCartouche(s, page),
                    const SizedBox(height: 10),
                    if (page == 293) ...[
                      const SizedBox(
                        height: bismillahH,
                        child: Center(
                          child: Text(
                            'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'ScheherazadeNew',
                              fontWeight: FontWeight.w600,
                              fontSize: 25,
                              height: 1.3,
                              color: MushafColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Expanded(
                      child: Center(
                        // Safety net: measurement already fits the text
                        // to the area; scaleDown guarantees no overflow
                        // (and no scroll) even if metrics differ.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: RichText(
                              key: Key('mushafPage_$page'),
                              textAlign: TextAlign.justify,
                              textDirection: TextDirection.rtl,
                              textScaler: scaler,
                              text: _mushafSpan(pageVerses, layout, scaler),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _pageFooter(page),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Header cartouche like the reference picture: thin gold-brown
  /// frame with a floral ornament at each end, juz/hizb on the right,
  /// surah name on the left (same positions in both languages).
  Widget _headerCartouche(AppState s, int page) {
    final (juz, hizb) = mushafJuzHizb(page);
    return SizedBox(
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            left: 9,
            right: 9,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: MushafColors.cream,
                border: Border.all(color: MushafColors.goldLine, width: 1.2),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${s.t('juz$juz')} | ${s.t('hizb$hizb')}',
                          style: const TextStyle(
                            fontFamily: 'ScheherazadeNew',
                            fontSize: 16.5,
                            height: 1.2,
                            color: MushafColors.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          s.isArabic ? 'سُورَةُ الكَهۡفِ' : 'Surah Al-Kahf',
                          style: const TextStyle(
                            fontFamily: 'ScheherazadeNew',
                            fontWeight: FontWeight.w600,
                            fontSize: 21,
                            height: 1.2,
                            color: MushafColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: OrnamentMedallion(size: 20),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: OrnamentMedallion(size: 20),
          ),
        ],
      ),
    );
  }

  /// Centred page-number footer in its ornate frame, like the
  /// reference picture: floral ornament, framed book icon + number,
  /// floral ornament.
  Widget _pageFooter(int page) {
    return SizedBox(
      height: 38,
      child: Row(
        key: Key('mushafPageFooter_$page'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const OrnamentMedallion(size: 18),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              color: MushafColors.cream,
              border: Border.all(color: MushafColors.goldLine, width: 1.1),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu_book_outlined,
                      size: 15, color: MushafColors.goldLine),
                  const SizedBox(width: 6),
                  Text(
                    arabicIndic(page),
                    style: const TextStyle(
                      fontFamily: 'ScheherazadeNew',
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      height: 1.1,
                      color: MushafColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const OrnamentMedallion(size: 18),
        ],
      ),
    );
  }

  /// Auto-fitted page layout, cached per page/size/scaler.
  final Map<String, MushafLayout> _fitCache = {};

  MushafLayout _fitLayout(int page, List<Verse> pageVerses, double width,
      double height, TextScaler scaler) {
    final key =
        '$page|${width.toStringAsFixed(1)}|${height.toStringAsFixed(1)}|${scaler.scale(10)}';
    return _fitCache.putIfAbsent(
      key,
      () => mushafFitLayout(pageVerses, width, height, scaler,
          openingPage: page == 293),
    );
  }

  /// Rendered page text: justified Scheherazade verses with floral
  /// medallion verse-end markers, like the printed mushaf. Tap or
  /// long-press on a verse (or its marker) opens the ayah menu; the
  /// playing verse is highlighted.
  TextSpan _mushafSpan(
      List<Verse> pageVerses, MushafLayout layout, TextScaler scaler) {
    final side = mushafMarkerSide(layout.fontSize, scaler);
    return TextSpan(
      style: TextStyle(
        fontFamily: 'ScheherazadeNew',
        fontSize: layout.fontSize,
        height: layout.lineHeight,
        color: MushafColors.ink,
      ),
      children: [
        for (final v in pageVerses) ...[
          TextSpan(
            text: '${v.ar.trim()} ',
            style: TextStyle(
              backgroundColor:
                  _playingAyah == v.n ? const Color(0xFFFFF3C4) : null,
            ),
            recognizer: _recognizerFor(v),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAyahMenu(v),
              onLongPress: () => _showAyahMenu(v),
              child: Container(
                key: Key('verseMarker_${v.n}'),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: VerseMedallion(verse: v.n, size: side),
              ),
            ),
          ),
          const TextSpan(text: ' '),
        ],
      ],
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
                            fontFamily: 'ScheherazadeNew',
                            fontSize: 21,
                            height: 2.0,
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
              style: const TextStyle(
                  fontFamily: 'Tajawal', color: Colors.white, fontSize: 13),
            ),
          ),
          IconButton(
            key: const Key('playerRepeat'),
            tooltip: s.t('repeat'),
            icon: Icon(
              Icons.repeat,
              color: widget.state.audio.repeatOne
                  ? AppColors.goldLight
                  : Colors.white54,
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

/// Fitted mushaf page layout (v1.2.2): font size and line-height
/// factor chosen together so the justified text block fills the
/// page height at printed-mushaf density, like the reference picture.
typedef MushafLayout = ({
  double fontSize,
  double lineHeight,
  int lines,
  double blockHeight,
});

/// Square side of a floral medallion verse marker for a page
/// [fontSize], including the user's text scaling so the measured
/// placeholder matches the rendered marker exactly.
double mushafMarkerSide(double fontSize, TextScaler scaler) =>
    (scaler.scale(fontSize) * 0.96).clamp(16.0, 32.0);

/// Measured page text at [fontSize]/[lineHeight] in [width], using
/// placeholders sized exactly like the rendered medallion markers.
/// Returns line count, block height, last-line width and the shortest
/// non-last line width (for the fill/justification checks).
({int lines, double height, double lastLineWidth, double shortestLineWidth})
    mushafMeasurePage(
  List<Verse> verses,
  double fontSize,
  double lineHeight,
  double width,
  TextScaler scaler,
) {
  final side = mushafMarkerSide(fontSize, scaler);
  final dims = <PlaceholderDimensions>[];
  final children = <InlineSpan>[];
  for (final v in verses) {
    children.add(TextSpan(text: '${v.ar.trim()} '));
    dims.add(PlaceholderDimensions(
      size: Size(side + 4, side), // + horizontal margins
      alignment: PlaceholderAlignment.middle,
      baseline: TextBaseline.alphabetic,
    ));
    children.add(WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      baseline: TextBaseline.alphabetic,
      child: SizedBox(width: side + 4, height: side),
    ));
    children.add(const TextSpan(text: ' '));
  }
  final tp = TextPainter(
    text: TextSpan(
      style: TextStyle(
        fontFamily: 'ScheherazadeNew',
        fontSize: fontSize,
        height: lineHeight,
        color: MushafColors.ink,
      ),
      children: children,
    ),
    textAlign: TextAlign.justify,
    textDirection: TextDirection.rtl,
    textScaler: scaler,
  );
  tp.setPlaceholderDimensions(dims);
  tp.layout(maxWidth: width);
  final metrics = tp.computeLineMetrics();
  var shortest = width;
  for (var i = 0; i + 1 < metrics.length; i++) {
    if (metrics[i].width < shortest) shortest = metrics[i].width;
  }
  return (
    lines: metrics.length,
    height: tp.height,
    lastLineWidth: metrics.isEmpty ? 0 : metrics.last.width,
    shortestLineWidth: metrics.length < 2 ? width : shortest,
  );
}

/// Chooses font size + line-height factor so a dense page's justified
/// text fills [height] at printed-mushaf density (line-height factor
/// around 2.0, as in the reference picture), with the largest readable
/// font. The opening page (293, Bismillah + 4 verses) caps the font
/// and centres, like a mushaf opening page.
MushafLayout mushafFitLayout(
  List<Verse> verses,
  double width,
  double height,
  TextScaler scaler, {
  required bool openingPage,
}) {
  const baseFactor = 2.05;
  if (openingPage) {
    var lo = 12.0;
    var hi = 30.0;
    if (mushafMeasurePage(verses, hi, baseFactor, width, scaler).height <=
        height) {
      final m = mushafMeasurePage(verses, hi, baseFactor, width, scaler);
      return (
        fontSize: hi,
        lineHeight: baseFactor,
        lines: m.lines,
        blockHeight: m.height,
      );
    }
    for (var i = 0; i < 14; i++) {
      final mid = (lo + hi) / 2;
      if (mushafMeasurePage(verses, mid, baseFactor, width, scaler).height <=
          height) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final m = mushafMeasurePage(verses, lo, baseFactor, width, scaler);
    return (
      fontSize: lo,
      lineHeight: baseFactor,
      lines: m.lines,
      blockHeight: m.height,
    );
  }

  // Factor that would make the block exactly fill the height at a
  // given font size (height scales almost linearly with the factor).
  double factorToFill(double fontSize) {
    final m = mushafMeasurePage(verses, fontSize, baseFactor, width, scaler);
    return baseFactor * height / m.height;
  }

  // Binary-search the font size whose fill factor is the reference
  // density, then check neighbours: prefer the largest font whose
  // fill factor stays in the printed-mushaf range, with a bonus when
  // the last line is reasonably full (no lone short last line).
  var lo = 10.5;
  var hi = 30.0;
  for (var i = 0; i < 14; i++) {
    final mid = (lo + hi) / 2;
    if (factorToFill(mid) > 2.08) {
      lo = mid; // block too short: font can grow
    } else {
      hi = mid;
    }
  }
  final centre = (lo + hi) / 2;
  double? bestSize;
  var bestScore = -1.0;
  for (var s = centre - 1.2; s <= centre + 1.2; s += 0.2) {
    if (s < 10.5 || s > 30) continue;
    final m = mushafMeasurePage(verses, s, baseFactor, width, scaler);
    final f = baseFactor * height / m.height;
    if (f < 1.90 || f > 2.32) continue;
    final score = s + (m.lastLineWidth > width * 0.55 ? 1.5 : 0);
    if (score > bestScore) {
      bestScore = score;
      bestSize = s;
    }
  }
  final fontSize = bestSize ?? centre;

  // Exact line-height factor so the measured block fills the height.
  var fLo = 1.80;
  var fHi = 2.45;
  for (var i = 0; i < 14; i++) {
    final mid = (fLo + fHi) / 2;
    if (mushafMeasurePage(verses, fontSize, mid, width, scaler).height <=
        height * 0.999) {
      fLo = mid;
    } else {
      fHi = mid;
    }
  }
  final m = mushafMeasurePage(verses, fontSize, fLo, width, scaler);
  return (
    fontSize: fontSize,
    lineHeight: fLo,
    lines: m.lines,
    blockHeight: m.height,
  );
}
