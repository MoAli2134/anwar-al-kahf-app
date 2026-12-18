import 'package:anwar_al_kahf/app.dart';
import 'package:anwar_al_kahf/data/models.dart';
import 'package:anwar_al_kahf/services/audio_service.dart';
import 'package:anwar_al_kahf/services/icon_service.dart';
import 'package:anwar_al_kahf/services/settings_service.dart';
import 'package:anwar_al_kahf/services/user_notes_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// NOTE: verses.json is loaded ONCE per test file (setUpAll) and shared:
/// repeated rootBundle.loadString calls across tests in one isolate proved
/// unreliable on this VM (second call never completed).
late List<Verse> _verses;

Future<AppState> makeState({UserNotesStore? notes}) async {
  final state = AppState(
    audio: FakeAudioService(),
    notes: notes ?? InMemoryUserNotesStore(),
    settings: InMemorySettingsStore(),
    icons: FakeIconService(),
  );
  state.verses = _verses;
  await state.init();
  return state;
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

/// Pump the app, wait out the 2.5s splash, land on the Home menu.
Future<void> pumpHome(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(AnwarApp(state: state));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2500));
  await _settle(tester);
}

/// Scroll a ListView until the target is built, searching in both
/// directions: the list may already be scrolled past the target.
Future<void> _scrollTo(
    WidgetTester tester, Finder scrollable, Finder target) async {
  for (final dir in [-300.0, 300.0]) {
    for (var i = 0; i < 20; i++) {
      if (target.evaluate().isNotEmpty) break;
      await tester.drag(scrollable, Offset(0, dir));
      await _settle(tester);
    }
    if (target.evaluate().isNotEmpty) break;
  }
  await tester.ensureVisible(target);
  await _settle(tester);
}

/// Scroll the Home ListView to a menu item and tap it.
Future<void> openMenuItem(WidgetTester tester, String title) async {
  await _scrollTo(tester, find.byType(ListView), find.text(title));
  await tester.tap(find.text(title));
  await _settle(tester);
}

/// Pop the top route directly: tester.pageBack() looks for a tooltip
/// 'Back', which is localised ('رجوع' in AR) and therefore not found.
Future<void> _goBack(WidgetTester tester) async {
  final ctx = tester.element(find.byType(Scaffold).last);
  Navigator.of(ctx).pop();
  await _settle(tester);
}

/// Set a narrow 320px-wide test viewport (returns a reset callback).
void setNarrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    _verses = await loadVerses();
  });

  group('v1.1.0 — cover and home', () {
    testWidgets('splash shows the FULL cover uncropped (BoxFit.contain)',
        (tester) async {
      final state = await makeState();
      await tester.pumpWidget(AnwarApp(state: state));
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image).first);
      expect(image.fit, BoxFit.contain);
      await tester.pump(const Duration(milliseconds: 2500));
      await _settle(tester);
      expect(find.text('السورة'), findsOneWidget);
    });

    testWidgets('Notes & Corrections is gone from the Home menu',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      expect(find.text('تنبيهات وتصحيحات'), findsNothing);
      expect(find.text('Notes'), findsNothing);
      // The Settings item is below the fold in the lazy ListView.
      await _scrollTo(tester, find.byType(ListView), find.text('الإعدادات'));
      expect(find.text('الإعدادات'), findsOneWidget);
    });

    testWidgets('language toggle switches ALL screens instantly',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      expect(find.text('السورة'), findsOneWidget);
      await tester.tap(find.text('EN'));
      await _settle(tester);
      expect(find.text('The Surah'), findsOneWidget);
      await _scrollTo(tester, find.byType(ListView), find.text('Settings'));
      expect(find.text('Settings'), findsOneWidget);
      await openMenuItem(tester, 'The Surah');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      // The Surah screen has no language button: go back Home to switch.
      await _goBack(tester);
      await tester.tap(find.text('ع'));
      await _settle(tester);
      await openMenuItem(tester, 'السورة');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
    });
  });

  group('v1.1.0 — Mushaf view', () {
    testWidgets('page 293 = verses 1-4 with header and Bismillah',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      // The page header text also appears on the page-picker button.
      expect(find.textContaining('٢٩٣'), findsWidgets);
      expect(find.text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ'),
          findsOneWidget);
      expect(find.byKey(const Key('verseMarker_1')), findsOneWidget);
      expect(find.byKey(const Key('verseMarker_4')), findsOneWidget);
    });

    testWidgets('next page goes to 294 = verses 5-15', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('mushafNextButton')));
      await _settle(tester);
      expect(find.byKey(const Key('mushafPage_294')), findsOneWidget);
      expect(find.textContaining('٢٩٤'), findsWidgets);
      expect(find.byKey(const Key('verseMarker_5')), findsOneWidget);
      expect(find.byKey(const Key('verseMarker_15')), findsOneWidget);
    });

    testWidgets('tap on a verse marker opens the ayah menu', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      expect(find.text('الآية 1'), findsOneWidget);
      expect(find.byKey(const Key('ayahMenu_tafsir')), findsOneWidget);
      expect(find.byKey(const Key('ayahMenu_asbab')), findsOneWidget);
      expect(find.byKey(const Key('ayahMenu_irab')), findsOneWidget);
      expect(find.byKey(const Key('ayahMenu_add')), findsOneWidget);
    });

    testWidgets('long-press on a verse opens the menu at 320px, AR',
        (tester) async {
      setNarrow(tester);
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      // At 320px the verse-1 marker sits below the fold of the page
      // scroll view: bring it on-screen first, then long-press it.
      await tester.ensureVisible(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      await tester.longPress(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      expect(find.text('الآية 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('long-press on a verse opens the menu at 320px, EN',
        (tester) async {
      setNarrow(tester);
      final state = await makeState();
      await pumpHome(tester, state);
      await tester.tap(find.text('EN'));
      await _settle(tester);
      await openMenuItem(tester, 'The Surah');
      await tester.ensureVisible(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      await tester.longPress(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      expect(find.text('Verse 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list view toggle keeps the verse list reachable',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('mushafToggleButton')));
      await _settle(tester);
      expect(find.byKey(const Key('verseCard_1')), findsOneWidget);
      await tester.tap(find.byKey(const Key('verseCard_1')));
      await _settle(tester);
      // The sheet subtitle is unique to the menu ('الآية 1' also labels
      // the list card itself).
      expect(find.text('ماذا تريد أن ترى لهذه الآية؟'), findsOneWidget);
      expect(find.byKey(const Key('ayahMenu_tafsir')), findsOneWidget);
    });
  });

  group('v1.1.0 — reciters', () {
    testWidgets('reciter picker lists all 4 reciters', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('reciterPickerButton')));
      await _settle(tester);
      // Banna's name also shows in the player bar as the current reciter.
      expect(find.text('محمود علي البنا'), findsWidgets);
      expect(find.text('محمد صديق المنشاوي'), findsOneWidget);
      expect(find.text('خالد الجليل'), findsOneWidget);
      expect(find.text('حسن صالح'), findsOneWidget);
    });

    testWidgets('switching to Minshawi applies; Jalil is full-surah only',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('reciterPickerButton')));
      await _settle(tester);
      await tester.tap(find.text('محمد صديق المنشاوي'));
      await _settle(tester);
      expect(state.audio.reciter.id, 'minshawi');
      // Minshawi plays per-ayah.
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('ayahMenu_audio')));
      await _settle(tester);
      expect((state.audio as FakeAudioService).playedAyahs, contains(1));
      await tester.tap(find.byKey(const Key('reciterPickerButton')));
      await _settle(tester);
      await tester.tap(find.text('خالد الجليل'));
      await _settle(tester);
      expect(state.audio.reciter.id, 'jalil');
      // Jalil is full-surah only: tapping the verse's audio entry plays
      // the whole surah instead of one ayah.
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('ayahMenu_audio')));
      await _settle(tester);
      expect((state.audio as FakeAudioService).playedFullSurahCount, 1);
    });

    testWidgets('Banna (default) offers per-ayah playback', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      expect(state.audio.reciter.id, 'banna');
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      expect(find.byKey(const Key('ayahMenu_audio')), findsOneWidget);
      await tester.tap(find.byKey(const Key('ayahMenu_audio')));
      await _settle(tester);
      expect((state.audio as FakeAudioService).playedAyahs, contains(1));
      expect((state.audio as FakeAudioService).playedFullSurahCount, 0);
    });
  });

  group('v1.1.0 — asbab', () {
    testWidgets('single surah-level story page, no per-verse placeholder',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'أسباب النزول');
      expect(find.textContaining('الفتية'), findsOneWidget);
      // The honesty note is the last card in a lazy ListView: scroll it
      // into view before asserting.
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await _settle(tester);
      expect(find.textContaining('الرواية المشهورة'), findsOneWidget);
      expect(find.text('لم يثبت سبب نزول خاص صحيح لهذه الآية.'),
          findsNothing);
    });

    testWidgets('ayah menu Asbab opens the surah story page',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('ayahMenu_asbab')));
      await _settle(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await _settle(tester);
      expect(find.textContaining('الرواية المشهورة'), findsOneWidget);
    });
  });

  group('v1.1.0 — meanings / commands skip empty verses', () {
    testWidgets('Meanings lists only verses that have a meaning',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'معاني الكلمات');
      expect(find.byKey(const Key('sectionVerse_meanings_1')),
          findsOneWidget);
      expect(find.byKey(const Key('sectionVerse_meanings_2')),
          findsOneWidget);
      // Verse 3 has no word meaning: skipped entirely, no placeholder.
      expect(find.byKey(const Key('sectionVerse_meanings_3')), findsNothing);
      expect(find.text('لا توجد معانٍ'), findsNothing);
      // Source label is shown on entries (a RichText: findRichText).
      expect(find.textContaining('غريب القرآن للخضيري', findRichText: true),
          findsWidgets);
    });

    testWidgets('Commands lists only verses that have a command',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الأوامر والنواهي');
      expect(find.byKey(const Key('sectionVerse_commands_1')),
          findsOneWidget);
      expect(find.byKey(const Key('sectionVerse_commands_3')), findsNothing);
      expect(find.text('لا يوجد أمر مباشر'), findsNothing);
    });
  });

  group('v1.1.0 — tafsir tiers', () {
    testWidgets('three tiers; only non-empty editions offered, no gap notes',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'التفسير');
      // The section builds one TafsirViewer per verse card: use .first.
      expect(find.byKey(const Key('tafsirTier_concise')).first,
          findsOneWidget);
      expect(find.byKey(const Key('tafsirTier_medium')).first,
          findsOneWidget);
      expect(find.byKey(const Key('tafsirTier_long')).first, findsOneWidget);
      expect(find.text('المختصرات'), findsWidgets);
      expect(find.byKey(const Key('tafsirEdition_muyassar')).first,
          findsOneWidget);
      expect(find.byKey(const Key('tafsirEdition_jalalayn')).first,
          findsOneWidget);
      // Medium tier: Waseet + Baghawi (verse 1 has both).
      await tester.tap(find.byKey(const Key('tafsirTier_medium')).first);
      await _settle(tester);
      expect(find.byKey(const Key('tafsirEdition_waseet')).first,
          findsOneWidget);
      expect(find.byKey(const Key('tafsirEdition_baghawi')).first,
          findsOneWidget);
      // Long tier: Qurtubi only — al-Miqbas was removed entirely.
      await tester.tap(find.byKey(const Key('tafsirTier_long')).first);
      await _settle(tester);
      expect(find.byKey(const Key('tafsirEdition_qurtubi')).first,
          findsOneWidget);
      expect(find.byKey(const Key('tafsirEdition_miqbas')), findsNothing);
      // No gap note anywhere in the UI.
      expect(find.textContaining('غير متوفر'), findsNothing);
    });

    testWidgets('Waseet-blank verse shows only Baghawi in the medium tier',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'التفسير');
      // Verse 20 has no Waseet text: scroll its card into view.
      final card = find.byKey(const Key('sectionVerse_tafsir_20'));
      await tester.ensureVisible(card);
      await _settle(tester);
      await tester.tap(find.descendant(
          of: card, matching: find.byKey(const Key('tafsirTier_medium'))));
      await _settle(tester);
      expect(
          find.descendant(
              of: card,
              matching: find.byKey(const Key('tafsirEdition_waseet'))),
          findsNothing);
      expect(
          find.descendant(
              of: card,
              matching: find.byKey(const Key('tafsirEdition_baghawi'))),
          findsOneWidget);
      // No gap note anywhere in the UI.
      expect(find.textContaining('غير متوفر'), findsNothing);
    });
  });

  group('v1.1.0 — user notes', () {
    testWidgets('add a meaning note from a section, then edit and delete',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'معاني الكلمات');
      await tester.tap(find.byKey(const Key('sectionAddButton')));
      await _settle(tester);
      // The dialog is open ('أضف من عندك' is also the section button's
      // label, so assert on the dialog's text field instead).
      expect(find.byKey(const Key('noteArField')), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('noteWordField')), 'اختبار');
      await tester.enterText(
          find.byKey(const Key('noteArField')), 'ملاحظة اختبارية');
      await tester.tap(find.byKey(const Key('noteSaveButton')));
      await _settle(tester);
      // The dialog prefixes a meaning note with its word: "word: text".
      expect(find.text('اختبار: ملاحظة اختبارية'), findsOneWidget);
      expect(find.text('من إضافتي'), findsWidgets);
      expect(state.notes.forVerseAndType(1, 'meaning').length, 1);

      // Edit it (the word field starts empty on edit, so the saved text
      // is just the Arabic text this time).
      await tester.tap(find.byIcon(Icons.edit).first);
      await _settle(tester);
      await tester.enterText(
          find.byKey(const Key('noteArField')), 'ملاحظة معدلة');
      await tester.tap(find.byKey(const Key('noteSaveButton')));
      await _settle(tester);
      expect(find.text('ملاحظة معدلة'), findsOneWidget);
      expect(find.text('اختبار: ملاحظة اختبارية'), findsNothing);

      // Delete it (confirm dialog).
      await tester.tap(find.byIcon(Icons.delete).first);
      await _settle(tester);
      expect(find.text('هل تريد حذف هذه الإضافة؟'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'حذف'));
      await _settle(tester);
      expect(find.text('ملاحظة معدلة'), findsNothing);
      expect(state.notes.forVerseAndType(1, 'meaning'), isEmpty);
    });

    testWidgets('add a note from the ayah menu for that verse',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      await tester.tap(find.byKey(const Key('verseMarker_1')));
      await _settle(tester);
      // The 'add' entry is the last tile in the sheet and sits below the
      // fold at 800x600: scroll it into view before tapping.
      await tester.ensureVisible(find.byKey(const Key('ayahMenu_add')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('ayahMenu_add')));
      await _settle(tester);
      await tester.enterText(
          find.byKey(const Key('noteArField')), 'تدبري الخاص');
      await tester.tap(find.byKey(const Key('noteSaveButton')));
      await _settle(tester);
      expect(state.notes.forVerse(1).length, 1);
      expect(state.notes.forVerse(1).first.ar, 'تدبري الخاص');
    });
  });

  group('v1.1.0 — settings: themes and icon picker', () {
    testWidgets('all 4 themes switch instantly and persist in the store',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الإعدادات');
      for (final theme in AppTheme.values) {
        await tester.tap(find.byKey(Key('theme_${theme.name}')));
        await _settle(tester);
        expect(state.theme, theme);
      }
      expect(state.settings.getString('theme'), 'blue');
    });

    testWidgets('theme switching works in English too', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await tester.tap(find.text('EN'));
      await _settle(tester);
      await openMenuItem(tester, 'Settings');
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Blue'), findsOneWidget);
      await tester.tap(find.byKey(const Key('theme_dark')));
      await _settle(tester);
      expect(state.theme, AppTheme.dark);
    });

    testWidgets('icon picker shows 3 variants and records the choice',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الإعدادات');
      expect(find.byKey(const Key('icon_default')), findsOneWidget);
      await _scrollTo(tester, find.byType(ListView),
          find.byKey(const Key('icon_cream')));
      expect(find.byKey(const Key('icon_cream')), findsOneWidget);
      expect(find.byKey(const Key('icon_gold')), findsOneWidget);
      await tester.tap(find.byKey(const Key('icon_cream')));
      await _settle(tester);
      expect(state.iconVariant, 'cream');
      expect((state.icons as FakeIconService).currentVariant, 'cream');
      expect(state.settings.getString('icon'), 'cream');
    });
  });

  group('v1.1.0 — narrow-width sweep (320px)', () {
    testWidgets('no overflow on Home, Surah, sections and Settings, AR',
        (tester) async {
      setNarrow(tester);
      final state = await makeState();
      await pumpHome(tester, state);
      expect(tester.takeException(), isNull);
      await openMenuItem(tester, 'السورة');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'معاني الكلمات');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'التفسير');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'الإعدادات');
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow on Home, Surah, sections and Settings, EN',
        (tester) async {
      setNarrow(tester);
      final state = await makeState();
      await pumpHome(tester, state);
      await tester.tap(find.text('EN'));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await openMenuItem(tester, 'The Surah');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'Word Meanings');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'Tafsir');
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await openMenuItem(tester, 'Settings');
      expect(tester.takeException(), isNull);
    });
  });

  group('v1.2.0 — Mohamed additions baked in, coloured and labelled', () {
    testWidgets('verses 5/9/17/19/21/24/26/28 show his additions in colour',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الأوامر والنواهي');
      const expected = {
        5: 'النهي عن الكذب',
        9: 'الهجرة من ارض الكفر اذا خيف علي الدين',
        17: 'التدبر في ايات الله',
        19: 'الطعام الطيب الحلال الوافر',
        21: 'الندب للاقتداء بهم\nالايمان بان وعد الله حق\nالنهي عن النزاع',
        24: 'طلب الهداية من الله',
        26: 'النهي عن اتخاذ الاولياء',
        28: 'الامر بالدعاء\nالنهي عن اتباع الهوي',
      };
      for (final entry in expected.entries) {
        final baked = find.byKey(Key('bakedAddition_${entry.key}'));
        await tester.ensureVisible(baked);
        await _settle(tester);
        expect(baked, findsOneWidget, reason: 'verse ${entry.key} baked');
        expect(
            find.descendant(of: baked, matching: find.text(entry.value)),
            findsOneWidget,
            reason: 'verse ${entry.key} text verbatim');
        expect(
            find.descendant(of: baked, matching: find.text('من إضافتي')),
            findsOneWidget,
            reason: 'verse ${entry.key} labelled');
        // Coloured background (default theme tint).
        final container = tester.widget<Container>(baked);
        final decoration = container.decoration! as BoxDecoration;
        expect(decoration.color, AppColors.goldLight.withOpacity(0.35));
      }
      // Verse 19 keeps the circle's own entries beside his addition.
      expect(find.textContaining('أكل الطعام الطيب الحلال'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('migration removes his local duplicates, keeps other notes',
        (tester) async {
      // Stand-in for his phone after v1.1.0: the same 8 entries stored
      // as local user notes, plus one unrelated note that must survive.
      final store = InMemoryUserNotesStore(const [
        UserNote(id: 'a', verse: 5, type: 'command', ar: 'النهي عن الكذب'),
        UserNote(
            id: 'b',
            verse: 9,
            type: 'command',
            ar: 'الهجرة من ارض الكفر اذا خيف علي الدين'),
        UserNote(
            id: 'c', verse: 17, type: 'command', ar: 'التدبر في ايات الله'),
        UserNote(
            id: 'd',
            verse: 19,
            type: 'command',
            ar: 'الطعام الطيب الحلال الوافر'),
        UserNote(
            id: 'f',
            verse: 21,
            type: 'command',
            ar: 'الندب للاقتداء بهم\nالايمان بان وعد الله حق\nالنهي عن النزاع'),
        UserNote(
            id: 'g', verse: 24, type: 'command', ar: 'طلب الهداية من الله'),
        UserNote(
            id: 'h',
            verse: 26,
            type: 'command',
            ar: 'النهي عن اتخاذ الاولياء'),
        UserNote(
            id: 'i',
            verse: 28,
            type: 'command',
            ar: 'الامر بالدعاء\nالنهي عن اتباع الهوي'),
        UserNote(
            id: 'e', verse: 10, type: 'command', ar: 'ملاحظة أخرى لا تمس'),
      ]);
      final state = await makeState(notes: store);
      // init() ran the migration: the 8 duplicates are gone, the
      // unrelated note survives untouched.
      expect(state.notes.notes.length, 1);
      expect(state.notes.notes.single.id, 'e');
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الأوامر والنواهي');
      final baked = find.byKey(const Key('bakedAddition_5'));
      await tester.ensureVisible(baked);
      await _settle(tester);
      // Shown exactly once — the baked-in copy, not a duplicate.
      expect(find.text('النهي عن الكذب'), findsOneWidget);
      // A multi-line baked addition is also shown exactly once.
      final baked21 = find.byKey(const Key('bakedAddition_21'));
      await tester.ensureVisible(baked21);
      await _settle(tester);
      expect(
          find.text(
              'الندب للاقتداء بهم\nالايمان بان وعد الله حق\nالنهي عن النزاع'),
          findsOneWidget);
      // The unrelated note is still there on verse 10.
      final other = find.text('ملاحظة أخرى لا تمس');
      await tester.ensureVisible(other);
      await _settle(tester);
      expect(other, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('v1.2.0 — per-ayah add/edit on every card', () {
    testWidgets('card button opens dialog for that verse; multiple entries',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'الأوامر والنواهي');
      final addButton = find.byKey(const Key('addToVerse_commands_6'));
      await tester.ensureVisible(addButton);
      await _settle(tester);
      await tester.tap(addButton);
      await _settle(tester);
      // Dialog opens for verse 6 with the command type pre-selected.
      expect(find.byKey(const Key('noteArField')), findsOneWidget);
      expect(find.text('أمر أو نهي'), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('noteArField')), 'إضافة أولى للآية ستة');
      await tester.tap(find.byKey(const Key('noteSaveButton')));
      await _settle(tester);
      expect(find.text('إضافة أولى للآية ستة'), findsOneWidget);
      expect(state.notes.forVerseAndType(6, 'command').length, 1);

      // Add a SECOND entry to the same verse: both must coexist.
      await tester.ensureVisible(addButton);
      await _settle(tester);
      await tester.tap(addButton);
      await _settle(tester);
      await tester.enterText(
          find.byKey(const Key('noteArField')), 'إضافة ثانية للآية ستة');
      await tester.tap(find.byKey(const Key('noteSaveButton')));
      await _settle(tester);
      expect(find.text('إضافة أولى للآية ستة'), findsOneWidget);
      expect(find.text('إضافة ثانية للآية ستة'), findsOneWidget);
      expect(state.notes.forVerseAndType(6, 'command').length, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every section card has an add button', (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'معاني الكلمات');
      expect(find.byKey(const Key('addToVerse_meanings_1')), findsOneWidget);
      await _goBack(tester);
      await openMenuItem(tester, 'التفسير');
      expect(find.byKey(const Key('addToVerse_tafsir_1')), findsOneWidget);
      await _goBack(tester);
      await openMenuItem(tester, 'الإعراب');
      expect(find.byKey(const Key('addToVerse_irab_1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('v1.2.0 — full-page mushaf', () {
    testWidgets('page fills screen, controls hide and return, swipe turns',
        (tester) async {
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      expect(find.byKey(const Key('mushafPageFooter_293')), findsOneWidget);
      // Controls visible by default, overlaid on the page.
      expect(find.byKey(const Key('playFullSurahButton')), findsOneWidget);
      expect(find.byKey(const Key('reciterPickerButton')), findsOneWidget);
      // Hide them: the page is now completely clear.
      await tester.tap(find.byKey(const Key('mushafControlsToggle')));
      await _settle(tester);
      expect(find.byKey(const Key('playFullSurahButton')), findsNothing);
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      // Bring them back with the handle.
      await tester.tap(find.byKey(const Key('mushafControlsToggle')));
      await _settle(tester);
      expect(find.byKey(const Key('playFullSurahButton')), findsOneWidget);
      // Swipe turns the page (RTL: drag right for the next page; the
      // drag must pass half the 800px test viewport to snap over).
      await tester.drag(
          find.byKey(const Key('mushafPageView')), const Offset(600, 0));
      await _settle(tester);
      expect(find.byKey(const Key('mushafPage_294')), findsOneWidget);
      expect(find.byKey(const Key('mushafPageFooter_294')), findsOneWidget);
      expect(find.byKey(const Key('verseMarker_5')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('full-page mushaf at 320px, AR and EN, no overflow',
        (tester) async {
      setNarrow(tester);
      final state = await makeState();
      await pumpHome(tester, state);
      await openMenuItem(tester, 'السورة');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(
          find.byKey(const Key('mushafPageView')), const Offset(300, 0));
      await _settle(tester);
      expect(find.byKey(const Key('mushafPage_294')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _goBack(tester);
      await tester.tap(find.text('EN'));
      await _settle(tester);
      await openMenuItem(tester, 'The Surah');
      expect(find.byKey(const Key('mushafPage_293')), findsOneWidget);
      expect(tester.takeException(), isNull);
      // LTR: drag left for the next page.
      await tester.drag(
          find.byKey(const Key('mushafPageView')), const Offset(-300, 0));
      await _settle(tester);
      expect(find.byKey(const Key('mushafPage_294')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
