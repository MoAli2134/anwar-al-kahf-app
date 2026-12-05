import 'dart:convert';
import 'package:flutter/services.dart';

/// One word-meaning entry.
class MeaningEntry {
  final String word;
  final String ar;
  final String en;
  const MeaningEntry({required this.word, required this.ar, required this.en});
  factory MeaningEntry.fromJson(Map<String, dynamic> j) => MeaningEntry(
        word: j['w'] as String,
        ar: j['ar'] as String,
        en: j['en'] as String,
      );
}

/// One command / prohibition entry.
class CommandEntry {
  final String ar;
  final String en;
  const CommandEntry({required this.ar, required this.en});
  factory CommandEntry.fromJson(Map<String, dynamic> j) =>
      CommandEntry(ar: j['ar'] as String, en: j['en'] as String);
}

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

/// A single verse of Surah Al-Kahf with all its study data.
class Verse {
  final int n;
  final String ar; // Uthmani Arabic text (Bismillah stripped from v1)
  final String en; // Sahih International translation
  final String tafsirAr; // Tafsir al-Muyassar (Arabic)
  final String tafsirEn; // Concise English rendering of al-Muyassar
  final List<MeaningEntry> meanings;
  final List<CommandEntry> commands;
  final List<IrabEntry> irab;

  const Verse({
    required this.n,
    required this.ar,
    required this.en,
    required this.tafsirAr,
    required this.tafsirEn,
    required this.meanings,
    required this.commands,
    required this.irab,
  });

  factory Verse.fromJson(Map<String, dynamic> j) => Verse(
        n: j['n'] as int,
        ar: j['ar'] as String,
        en: j['en'] as String,
        tafsirAr: j['tafsirAr'] as String,
        tafsirEn: j['tafsirEn'] as String,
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

/// Per-ayah audio URL for Sheikh Mahmoud Ali Al-Banna (Murattal, Hafs).
/// Verified 200 OK on 2026-12-05 for 018001 / 018090 / 018110.
String ayahAudioUrl(int n) =>
    'https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018${n.toString().padLeft(3, '0')}.mp3';

/// Full-surah fallback files (verified).
const String fullSurahAudioUrlPrimary =
    'https://server8.mp3quran.net/bna/018.mp3';
const String fullSurahAudioUrlFallback =
    'https://cdn.mp3quran.net/audio/mahmoud-banna/r1/018.mp3';
