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
}
