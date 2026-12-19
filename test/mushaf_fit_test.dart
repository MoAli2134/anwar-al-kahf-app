import 'package:anwar_al_kahf/app.dart';
import 'package:anwar_al_kahf/data/models.dart';
import 'package:anwar_al_kahf/screens/surah_screen.dart';
import 'package:anwar_al_kahf/services/audio_service.dart';
import 'package:anwar_al_kahf/services/icon_service.dart';
import 'package:anwar_al_kahf/services/settings_service.dart';
import 'package:anwar_al_kahf/services/user_notes_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mushaf page-fit tests (v1.2.1, extended v1.2.2). Kept in their own
/// file because they load the real fonts: without them the test
/// font's square glyphs make every page look far denser than on a
/// phone, so auto-fit sizes would be meaningless.
late List<Verse> _verses;

Future<void> _loadFonts() async {
  const families = {
    'Amiri': ['Amiri-Regular', 'Amiri-Bold'],
    'ScheherazadeNew': ['ScheherazadeNew-Regular', 'ScheherazadeNew-SemiBold'],
    'Tajawal': ['Tajawal-Regular', 'Tajawal-Medium', 'Tajawal-Bold'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final f in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

Future<AppState> _makeState({bool english = false}) async {
  final state = AppState(
    audio: FakeAudioService(),
    notes: InMemoryUserNotesStore(),
    settings: InMemorySettingsStore(),
    icons: FakeIconService(),
  );
  state.verses = _verses;
  await state.init();
  if (english) state.setLanguage('en');
  return state;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) break;
  }
  await tester.pump();
}

Future<void> _pumpMushaf(
    WidgetTester tester, AppState state, int initialAyah) async {
  await tester.pumpWidget(
    MaterialApp(
      home: AnimatedBuilder(
        animation: state,
        builder: (_, __) => Directionality(
          textDirection: state.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: SurahScreen(
              key: UniqueKey(), state: state, initialAyah: initialAyah),
        ),
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFonts();
    _verses = await loadVerses();
  });

  group('v1.2.2 — mushaf page fits screen, fills height, justified', () {
    // (viewport, minimum dense-page font size, Scheherazade metrics)
    const sizes = <(Size, double)>[
      (Size(320, 568), 12.5),
      (Size(360, 640), 14.0),
      (Size(390, 844), 17.0),
    ];
    // Short page, reference-picture page, longest page.
    const pages = <(int, int)>[(293, 1), (303, 84), (304, 98)];

    for (final (size, minFont) in sizes) {
      for (final english in [false, true]) {
        testWidgets(
            'pages 293/303/304 fit ${size.width}x${size.height} '
            '${english ? 'EN' : 'AR'}', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          final state = await _makeState(english: english);
          for (final (page, firstAyah) in pages) {
            await _pumpMushaf(tester, state, firstAyah);
            expect(find.byKey(Key('mushafPage_$page')), findsOneWidget,
                reason: 'page $page at $size');
            expect(find.byKey(Key('mushafPageFooter_$page')), findsOneWidget);
            // No scrollable page content: the page is static.
            expect(
              find.descendant(
                of: find.byType(SurahScreen),
                matching: find.byType(SingleChildScrollView),
              ),
              findsNothing,
            );
            // Controls start hidden; only the floating icon shows.
            expect(find.byKey(const Key('playFullSurahButton')), findsNothing);
            expect(find.byKey(const Key('mushafControlsFab')), findsOneWidget);
            // Every verse marker of the page is on screen.
            final pageVerses = _verses.where((v) => v.page == page).toList();
            for (final v in pageVerses) {
              final rect =
                  tester.getRect(find.byKey(Key('verseMarker_${v.n}')));
              expect(rect.left, greaterThanOrEqualTo(-1),
                  reason: 'marker ${v.n} left at $size page $page');
              expect(rect.right, lessThanOrEqualTo(size.width + 1),
                  reason: 'marker ${v.n} right at $size page $page');
              expect(rect.top, greaterThanOrEqualTo(-1),
                  reason: 'marker ${v.n} top at $size page $page');
              expect(rect.bottom, lessThanOrEqualTo(size.height + 1),
                  reason: 'marker ${v.n} bottom at $size page $page');
            }
            // v1.2.2 layout: justified text filling the page height
            // at printed-mushaf density (real Scheherazade metrics).
            final textW = size.width - 32;
            final textH = size.height - 124 - (page == 293 ? 50 : 0);
            final layout = mushafFitLayout(
                pageVerses, textW, textH, TextScaler.noScaling,
                openingPage: page == 293);
            expect(layout.fontSize,
                greaterThanOrEqualTo(page == 293 ? 26 : minFont),
                reason: 'font size page $page at $size');
            expect(layout.blockHeight, lessThanOrEqualTo(textH + 1),
                reason: 'block fits page $page at $size');
            if (page != 293) {
              // Dense pages fill the text area, no empty gap.
              expect(layout.blockHeight, greaterThanOrEqualTo(textH * 0.97),
                  reason: 'block fills page $page at $size');
              expect(layout.lineHeight, inInclusiveRange(1.85, 2.35),
                  reason: 'line density page $page at $size');
            }
            // Every line except the last is justified flush to both
            // margins, like the printed mushaf.
            final measured = mushafMeasurePage(pageVerses, layout.fontSize,
                layout.lineHeight, textW, TextScaler.noScaling);
            expect(measured.shortestLineWidth, greaterThanOrEqualTo(textW - 1),
                reason: 'justified lines page $page at $size');
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  });
}
