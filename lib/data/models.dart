import 'dart:convert';
import 'package:flutter/services.dart';

/// Arabic-Indic digits for Mushaf verse markers and page numbers.
String arabicIndic(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => digits[int.parse(c)]).join();
}

/// One word-meaning entry. `source` names the reference the entry was
/// taken from, where known (v1.0.0 entries: Gharib Al-Quran by Al-Khudairi
/// + Al-Muyassar fi Al-Gharib).
class MeaningEntry {
  final String word;
  final String ar;
  final String en;
  final String source;
  const MeaningEntry(
      {required this.word,
      required this.ar,
      required this.en,
      this.source = ''});
  factory MeaningEntry.fromJson(Map<String, dynamic> j) => MeaningEntry(
        word: j['w'] as String,
        ar: j['ar'] as String,
        en: j['en'] as String,
        source: (j['src'] as String?) ?? '',
      );
  Map<String, dynamic> toJson() => {
        'w': word,
        'ar': ar,
        'en': en,
        if (source.isNotEmpty) 'src': source,
      };
}

/// One command / prohibition entry. [mine] marks Mohamed's own additions
/// (v1.2.0, from his 18 Dec 2026 screenshots), baked into the data
/// verbatim and rendered in a distinct colour labelled من إضافتي —
/// clearly his, not the circle's original entries. No English rendering
/// is invented for them: [en] is empty and the app shows his Arabic text
/// in both languages.
class CommandEntry {
  final String ar;
  final String en;
  final bool mine;
  const CommandEntry({required this.ar, required this.en, this.mine = false});
  factory CommandEntry.fromJson(Map<String, dynamic> j) => CommandEntry(
        ar: j['ar'] as String,
        en: (j['en'] as String?) ?? '',
        mine: (j['mine'] as bool?) ?? false,
      );

  /// Text to show in the current language (Arabic when no English
  /// rendering exists — Mohamed's additions).
  String text(bool isArabic) => (isArabic || en.isEmpty) ? ar : en;
}

/// Mohamed's eight additions baked into the commands data in v1.2.0
/// (verbatim incl. line breaks; verse -> Arabic text). Also used by the
/// first-run migration that removes the matching local user notes from
/// his phone so each addition is not shown twice.
const Map<int, String> mohamedBakedAdditions = {
  5: 'النهي عن الكذب',
  9: 'الهجرة من ارض الكفر اذا خيف علي الدين',
  17: 'التدبر في ايات الله',
  19: 'الطعام الطيب الحلال الوافر',
  21: 'الندب للاقتداء بهم\nالايمان بان وعد الله حق\nالنهي عن النزاع',
  24: 'طلب الهداية من الله',
  26: 'النهي عن اتخاذ الاولياء',
  28: 'الامر بالدعاء\nالنهي عن اتباع الهوي',
};

/// One key-word i'rab entry.
class IrabEntry {
  final String word;
  final String ar;
  final String en;
  const IrabEntry({required this.word, required this.ar, required this.en});
  factory IrabEntry.fromJson(Map<String, dynamic> j) => IrabEntry(
        word: j['word'] as String,
        ar: j['ar'] as String,
        en: j['en'] as String,
      );
}

/// Tafsir tiers (v1.1.0). Concise and medium have two tafsirs each;
/// the long tier is al-Qurtubi only — Tanwir al-Miqbas was removed
/// entirely (user: no empty content at all) because its source returns
/// no text for any verse of this surah. All Arabic except the concise
/// English rendering of al-Muyassar.
enum TafsirTier { concise, medium, long }

/// One tafsir edition inside a tier.
class TafsirEdition {
  final String id; // e.g. 'jalalayn'
  final String nameAr;
  final String nameEn;
  final TafsirTier tier;
  const TafsirEdition(this.id, this.nameAr, this.nameEn, this.tier);
}

const List<TafsirEdition> tafsirEditions = [
  TafsirEdition('muyassar', 'التفسير الميسر', 'Tafsir al-Muyassar',
      TafsirTier.concise),
  TafsirEdition('jalalayn', 'تفسير الجلالين', 'Tafsir al-Jalalayn',
      TafsirTier.concise),
  TafsirEdition('waseet', 'التفسير الوسيط', 'Tafsir al-Waseet',
      TafsirTier.medium),
  TafsirEdition('baghawi', 'تفسير البغوي', 'Tafsir al-Baghawi',
      TafsirTier.medium),
  TafsirEdition('qurtubi', 'تفسير القرطبي', 'Tafsir al-Qurtubi',
      TafsirTier.long),
];

/// A single verse of Surah Al-Kahf with all its study data.
class Verse {
  final int n;
  final String ar; // Uthmani Arabic text (Bismillah stripped from v1)
  final String en; // Sahih International translation
  final int page; // Mushaf page (293-304)
  final String tafsirAr; // Tafsir al-Muyassar (Arabic)
  final String tafsirEn; // Concise English rendering of al-Muyassar
  final String tafsirJalalayn;
  final String tafsirWaseet;
  final String tafsirBaghawi;
  final String tafsirQurtubi;
  final List<MeaningEntry> meanings;
  final List<CommandEntry> commands;
  final List<IrabEntry> irab;

  const Verse({
    required this.n,
    required this.ar,
    required this.en,
    required this.page,
    required this.tafsirAr,
    required this.tafsirEn,
    this.tafsirJalalayn = '',
    this.tafsirWaseet = '',
    this.tafsirBaghawi = '',
    this.tafsirQurtubi = '',
    required this.meanings,
    required this.commands,
    required this.irab,
  });

  /// Text of one tafsir edition for this verse ('' when unavailable).
  String tafsirText(String editionId) {
    switch (editionId) {
      case 'muyassar':
        return tafsirAr;
      case 'jalalayn':
        return tafsirJalalayn;
      case 'waseet':
        return tafsirWaseet;
      case 'baghawi':
        return tafsirBaghawi;
      case 'qurtubi':
        return tafsirQurtubi;
      default:
        return '';
    }
  }

  factory Verse.fromJson(Map<String, dynamic> j) => Verse(
        n: j['n'] as int,
        ar: j['ar'] as String,
        en: j['en'] as String,
        page: (j['page'] as int?) ?? 293,
        tafsirAr: j['tafsirAr'] as String,
        tafsirEn: j['tafsirEn'] as String,
        tafsirJalalayn: (j['tafsirJalalayn'] as String?) ?? '',
        tafsirWaseet: (j['tafsirWaseet'] as String?) ?? '',
        tafsirBaghawi: (j['tafsirBaghawi'] as String?) ?? '',
        tafsirQurtubi: (j['tafsirQurtubi'] as String?) ?? '',
        meanings: (j['meanings'] as List)
            .map((e) => MeaningEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        commands: (j['commands'] as List)
            .map((e) => CommandEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        irab: (j['irab'] as List)
            .map((e) => IrabEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Loads the bundled verses data (assets/data/verses.json).
Future<List<Verse>> loadVerses() async {
  final raw = await rootBundle.loadString('assets/data/verses.json');
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  final list = decoded['verses'] as List;
  return list
      .map((e) => Verse.fromJson(e as Map<String, dynamic>))
      .toList()
    ..sort((a, b) => a.n.compareTo(b.n));
}

/// Mushaf page ranges for Surah Al-Kahf (verified from ar.json `page`).
/// page -> [first verse, last verse]
const Map<int, List<int>> mushafPages = {
  293: [1, 4],
  294: [5, 15],
  295: [16, 20],
  296: [21, 27],
  297: [28, 34],
  298: [35, 45],
  299: [46, 53],
  300: [54, 61],
  301: [62, 74],
  302: [75, 83],
  303: [84, 97],
  304: [98, 110],
};

/// Juz / hizb for a Mushaf page of Al-Kahf (verified from ar.json:
/// verses 1-74 are Juz 15 / Hizb 30, verses 75-110 Juz 16 / Hizb 31).
(int, int) mushafJuzHizb(int page) => page <= 301 ? (15, 30) : (16, 31);

/// One reciter. `perAyahBase` is null when no per-ayah files exist and
/// the reciter is full-surah only.
class Reciter {
  final String id;
  final String nameAr;
  final String nameEn;
  final String? perAyahBase; // e.g. https://everyayah.com/data/.../018NNN.mp3
  final String fullSurahUrl;
  final String? fullSurahFallback;
  const Reciter({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.perAyahBase,
    required this.fullSurahUrl,
    this.fullSurahFallback,
  });

  bool get hasPerAyah => perAyahBase != null;

  String ayahUrl(int n) =>
      '${perAyahBase!}${n.toString().padLeft(3, '0')}.mp3';
}

const List<Reciter> reciters = [
  Reciter(
    id: 'banna',
    nameAr: 'محمود علي البنا',
    nameEn: 'Mahmoud Ali Al-Banna',
    perAyahBase: 'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018',
    fullSurahUrl: 'https://cdn.mp3quran.net/audio/mahmoud-banna/r1/018.mp3',
    fullSurahFallback: 'https://server8.mp3quran.net/bna/018.mp3',
  ),
  Reciter(
    id: 'minshawi',
    nameAr: 'محمد صديق المنشاوي',
    nameEn: 'Muhammad Siddiq Al-Minshawi',
    perAyahBase: 'https://everyayah.com/data/Menshawi_32kbps/018',
    fullSurahUrl:
        'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/018.mp3',
  ),
  Reciter(
    id: 'jalil',
    nameAr: 'خالد الجليل',
    nameEn: 'Khaled Al-Jalil',
    // No per-ayah files exist (EveryAyah 404, verified 6 Dec 2026).
    fullSurahUrl: 'https://cdn.mp3quran.net/audio/khalid-jalil/r1/018.mp3',
  ),
  Reciter(
    id: 'saleh',
    nameAr: 'حسن صالح',
    nameEn: 'Hassan Saleh',
    // No per-ayah files exist (EveryAyah 404, verified 6 Dec 2026).
    fullSurahUrl: 'https://cdn.mp3quran.net/audio/hassan-saleh/r1/018.mp3',
  ),
];

/// Per-ayah audio URL for the default reciter (Banna) — kept for tests.
String ayahAudioUrl(int n) => reciters.first.ayahUrl(n);

/// Full-surah fallback files for the default reciter (verified).
const String fullSurahAudioUrlPrimary =
    'https://server8.mp3quran.net/bna/018.mp3';
const String fullSurahAudioUrlFallback =
    'https://cdn.mp3quran.net/audio/mahmoud-banna/r1/018.mp3';
