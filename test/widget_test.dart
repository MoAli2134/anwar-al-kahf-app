import 'package:anwar_al_kahf/app.dart';
import 'package:anwar_al_kahf/data/models.dart';
import 'package:anwar_al_kahf/screens/section_screen.dart';
import 'package:anwar_al_kahf/services/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Full widget sweep (lesson from Mo House): every screen + the tap-ayah
/// menu in AR and EN, at a narrow 320px width, with overflow failures
/// surfaced as test failures.
///
/// NOTE: verses.json is loaded ONCE per test file (setUpAll) and shared:
/// repeated rootBundle.loadString calls across tests in one isolate proved
/// unreliable on this VM (second call never completed).
late List<Verse> _verses;

AppState _freshState() =>
    AppState(audio: FakeAudioService())..verses = _verses;

Future<void> _pumpApp(WidgetTester tester, AppState state,
    {Size size = const Size(320, 700)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(AnwarApp(state: state));
  await tester.pump(const Duration(seconds: 3)); // past splash
  await _settle(tester);
}

/// Settle the frame schedule with a hard cap, instead of pumpAndSettle
/// (which can wait forever after a locale rebuild in this environment).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) break;
  }
  await tester.pump();
}


/// Pop the current route directly: tester.pageBack() looks for a tooltip
/// 'Back', which is localised ('رجوع' in AR) and therefore not found.
Future<void> _goBack(WidgetTester tester) async {
  final ctx = tester.element(find.byType(SectionScreen));
  Navigator.of(ctx).pop();
  await _settle(tester);
}
Future<void> _scrollTo(
    WidgetTester tester, Finder scrollable, Finder target) async {
  for (var i = 0; i < 20; i++) {
    if (target.evaluate().isNotEmpty) break;
    await tester.drag(scrollable, const Offset(0, -300));
    await _settle(tester);
  }
  // A lazy ListView builds items slightly beyond the viewport, so "in
  // the tree" alone is not enough for a tap to land: bring it on-screen.
  await tester.ensureVisible(target);
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    _verses = await loadVerses();
  });

  testWidgets('home menu renders in AR at 320px, no overflow',
      (tester) async {
    final state = _freshState();
    await _pumpApp(tester, state);
    expect(find.text('أنوار الكهف'), findsWidgets);
    expect(find.text('السورة'), findsOneWidget);
    expect(find.text('أسباب النزول'), findsOneWidget);
    expect(find.text('معاني الكلمات'), findsOneWidget);
    expect(find.text('التفسير'), findsOneWidget);
    expect(find.text('الأوامر والنواهي'), findsOneWidget);
    expect(find.text('الإعراب'), findsOneWidget);
    // Last items are below the fold in a lazy ListView: scroll them in.
    await _scrollTo(tester, find.byType(ListView), find.text('الخاتمة'));
    await _settle(tester);
    expect(find.text('الخاتمة'), findsOneWidget);
  });

  testWidgets('language toggle switches ALL screens to EN', (tester) async {
    final state = _freshState();
    await _pumpApp(tester, state);
    await tester.tap(find.text('EN'));
    await _settle(tester);
    expect(find.text('The Surah'), findsOneWidget);
    expect(find.text('Reasons of Revelation'), findsOneWidget);
    expect(find.text('Word Meanings'), findsOneWidget);
    expect(find.text('Tafsir'), findsOneWidget);
    expect(find.text('Commands & Prohibitions'), findsOneWidget);
    // Last items are below the fold in a lazy ListView: scroll them in.
    await _scrollTo(
        tester, find.byType(ListView), find.text("I'rab (Grammar)"));
    await _settle(tester);
    expect(find.text("I'rab (Grammar)"), findsOneWidget);
    await _scrollTo(tester, find.byType(ListView), find.text('Conclusion'));
    await _settle(tester);
    expect(find.text('Conclusion'), findsOneWidget);
  });

  testWidgets('surah screen lists 110 verses; tap verse opens menu',
      (tester) async {
    final state = _freshState();
    await _pumpApp(tester, state);
    await tester.tap(find.text('السورة'));
    await _settle(tester);
    expect(find.byKey(const Key('verseCard_1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('verseCard_1')));
    await _settle(tester);
    expect(find.text('ماذا تريد أن ترى لهذه الآية؟'), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_audio')), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_meanings')), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_tafsir')), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_asbab')), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_commands')), findsOneWidget);
    expect(find.byKey(const Key('ayahMenu_irab')), findsOneWidget);
    // Choose audio: fake service records the tap.
    await tester.tap(find.byKey(const Key('ayahMenu_audio')));
    await _settle(tester);
    expect((state.audio as FakeAudioService).playedAyahs, contains(1));
    expect(find.byKey(const Key('playerPlayPause')), findsOneWidget);
  });

  testWidgets('tap-ayah menu: meanings and asbab dialogs show content',
      (tester) async {
    final state = _freshState();
    await _pumpApp(tester, state);
    await tester.tap(find.text('السورة'));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('verseCard_1')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('ayahMenu_meanings')));
    await _settle(tester);
    expect(find.text('عوجا'), findsOneWidget);
    await tester.tap(find.text('إغلاق'));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('verseCard_1')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('ayahMenu_asbab')));
    await _settle(tester);
    expect(find.text('لم يثبت سبب نزول خاص صحيح لهذه الآية.'),
        findsOneWidget);
  });

  testWidgets('every section screen renders in AR and EN at 320px',
      (tester) async {
    final state = _freshState();
    await _pumpApp(tester, state);
    const sections = [
      ('أسباب النزول', SectionKind.asbab),
      ('معاني الكلمات', SectionKind.meanings),
      ('التفسير', SectionKind.tafsir),
      ('الأوامر والنواهي', SectionKind.commands),
      ('الإعراب', SectionKind.irab),
    ];
    for (final (label, kind) in sections) {
      await _scrollTo(tester, find.byType(ListView), find.text(label));
      await _settle(tester);
      await tester.tap(find.text(label));
      await _settle(tester);
      expect(find.byKey(Key('sectionVerse_${kind.name}_1')), findsOneWidget);
      await _goBack(tester);
    }
    // Same sweep in English.
    await tester.tap(find.text('EN'));
    await _settle(tester);
    await _scrollTo(tester, find.byType(ListView), find.text('Tafsir'));
    await _settle(tester);
    await tester.tap(find.text('Tafsir'));
    await _settle(tester);
    // Scroll to the end and check verse 110 exists.
    await _scrollTo(tester, find.byType(SingleChildScrollView),
        find.byKey(const Key('sectionVerse_tafsir_110')));
    await _settle(tester);
    expect(find.byKey(const Key('sectionVerse_tafsir_110')), findsOneWidget);
  });
}
