import 'package:anwar_al_kahf/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('verses.json: all 110 verses complete', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final verses = await loadVerses();
    expect(verses.length, 110);
    for (var i = 0; i < 110; i++) {
      final v = verses[i];
      expect(v.n, i + 1, reason: 'verse order');
      expect(v.ar.trim(), isNotEmpty, reason: 'v${v.n} arabic');
      expect(v.en.trim(), isNotEmpty, reason: 'v${v.n} english');
      expect(v.tafsirAr.trim(), isNotEmpty, reason: 'v${v.n} tafsirAr');
      expect(v.tafsirEn.trim(), isNotEmpty, reason: 'v${v.n} tafsirEn');
      expect(v.irab.length, greaterThanOrEqualTo(2),
          reason: 'v${v.n} irab >= 2');
      for (final e in v.irab) {
        expect(e.word.trim(), isNotEmpty);
        expect(e.ar.trim(), isNotEmpty);
        expect(e.en.trim(), isNotEmpty);
      }
      for (final m in v.meanings) {
        expect(m.word.trim(), isNotEmpty);
        expect(m.ar.trim(), isNotEmpty);
        expect(m.en.trim(), isNotEmpty);
      }
    }
    // Spot checks against the Quran (Uthmani text).
    expect(verses[0].ar.startsWith('ٱلۡحَمۡدُ'), true);
    expect(verses[89].ar.contains('مَطۡلِعَ ٱلشَّمۡسِ'), true);
    expect(verses[109].ar.contains('فَلۡیَعۡمَلۡ'), true);
    // Coverage counts.
    expect(verses.where((v) => v.meanings.isNotEmpty).length,
        greaterThanOrEqualTo(70));
    expect(verses.where((v) => v.commands.isNotEmpty).length,
        greaterThanOrEqualTo(50));
    // v1.1.0: Mushaf pages 293-304.
    expect(verses[0].page, 293);
    expect(verses[3].page, 293);
    expect(verses[4].page, 294);
    expect(verses[14].page, 294);
    expect(verses[15].page, 295);
    expect(verses[97].page, 304);
    expect(verses[109].page, 304);
    for (final v in verses) {
      expect(v.page, inInclusiveRange(293, 304), reason: 'v${v.n} page');
    }
    // v1.1.0: tafsir tiers present. Al-Miqbas was removed entirely
    // (user: no empty content at all) — its source returns no text for
    // any verse of this surah. Al-Waseet is blank on 8 verses and the
    // app simply does not offer it for those verses.
    expect(tafsirEditions.length, 5);
    expect(
        tafsirEditions
            .where((e) => e.tier == TafsirTier.long)
            .map((e) => e.id)
            .toList(),
        ['qurtubi']);
    expect(verses.where((v) => v.tafsirJalalayn.trim().isNotEmpty).length,
        110);
    expect(verses.where((v) => v.tafsirBaghawi.trim().isNotEmpty).length,
        110);
    expect(verses.where((v) => v.tafsirQurtubi.trim().isNotEmpty).length,
        110);
    expect(verses.where((v) => v.tafsirWaseet.trim().isNotEmpty).length,
        102);
    expect(verses.where((v) => v.tafsirWaseet.trim().isEmpty).map((v) => v.n).toList(),
        [20, 30, 31, 36, 41, 70, 98, 106]);
    // Every tier has at least one non-empty edition for every verse —
    // the invariant the viewer relies on (no gap notes needed).
    for (final v in verses) {
      for (final tier in TafsirTier.values) {
        expect(
            tafsirEditions.any((e) =>
                e.tier == tier && v.tafsirText(e.id).trim().isNotEmpty),
            true,
            reason: 'v${v.n} tier ${tier.name} has no edition');
      }
    }
    // Meanings carry their source label.
    expect(verses.expand((v) => v.meanings).every((m) => m.source.isNotEmpty),
        true);
    // v1.2.0: Mohamed's eight additions baked in verbatim, flagged mine.
    final mine = {
      for (final v in verses)
        for (final c in v.commands)
          if (c.mine) v.n: c.ar,
    };
    expect(mine, mohamedBakedAdditions);
    expect(verses.expand((v) => v.commands).length, 70);
    expect(verses.where((v) => v.commands.isNotEmpty).length, 60);
    // No English rendering is invented for his additions.
    expect(
        verses
            .expand((v) => v.commands)
            .where((c) => c.mine)
            .every((c) => c.en.isEmpty),
        true);
  });

  test('audio URLs follow the verified pattern', () {
    expect(ayahAudioUrl(1),
        'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018001.mp3');
    expect(ayahAudioUrl(90),
        'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018090.mp3');
    expect(ayahAudioUrl(110),
        'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018110.mp3');
    expect(fullSurahAudioUrlPrimary, contains('mp3quran.net'));
  });

  test('reciters: 4 reciters, per-ayah only where verified', () {
    expect(reciters.length, 4);
    expect(reciters.map((r) => r.id).toList(),
        ['banna', 'minshawi', 'jalil', 'saleh']);
    // Banna + Minshawi: per-ayah files verified 200 OK.
    expect(reciters[0].hasPerAyah, true);
    expect(reciters[0].ayahUrl(1),
        'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018001.mp3');
    expect(reciters[1].hasPerAyah, true);
    expect(reciters[1].ayahUrl(90),
        'https://everyayah.com/data/Menshawi_32kbps/018090.mp3');
    // Khaled Al-Jalil + Hassan Saleh: full-surah only (EveryAyah 404).
    expect(reciters[2].hasPerAyah, false);
    expect(reciters[2].fullSurahUrl,
        'https://cdn.mp3quran.net/audio/khalid-jalil/r1/018.mp3');
    expect(reciters[3].hasPerAyah, false);
    expect(reciters[3].fullSurahUrl,
        'https://cdn.mp3quran.net/audio/hassan-saleh/r1/018.mp3');
  });

  test('mushaf page ranges cover all 110 verses', () {
    expect(mushafPages.length, 12);
    var covered = <int>{};
    mushafPages.forEach((page, range) {
      expect(range[0], lessThanOrEqualTo(range[1]));
      for (var n = range[0]; n <= range[1]; n++) {
        expect(covered.add(n), true, reason: 'verse $n on two pages');
      }
    });
    expect(covered.length, 110);
    expect(mushafPages[293], [1, 4]);
    expect(mushafPages[294], [5, 15]);
    expect(mushafPages[304], [98, 110]);
  });
}
