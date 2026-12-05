# أنوار الكهف — Anwar Al-Kahf

A native Flutter Android app (v1.0.0) for studying **Surah Al-Kahf (110 verses)**:
text, verse-by-verse audio, word meanings, tafsir, reasons of revelation,
commands & prohibitions, and i'rab — whole app bilingual **Arabic / English**
(Arabic default, EN toggle switches every screen instantly).

## What is inside (v1.0.0 — complete)

| Section (final order) | Content |
|---|---|
| 1. Intro | Short intro (AR + EN) |
| 2. The Surah + audio | All 110 verses: Uthmani Arabic + Sahih International English, tap any verse for a menu |
| 3. Asbab al-Nuzul | Strict authenticity rule: no authentic specific report is established for any verse — stated explicitly, never invented |
| 4. Word meanings | 105 word entries across 74 verses (circle's extraction) |
| 5. Tafsir | Tafsir al-Muyassar (Arabic) + concise English rendering, every verse |
| 6. Commands & Prohibitions | 62 entries across 56 verses (circle's extraction); verses without one say so explicitly |
| 7. I'rab | 2–4 key words per verse, all 110 verses |
| 8. Conclusion | Short conclusion (AR + EN) |
| + Notes | The 7 attribution corrections from the review |
| + Sources | Full source list |

**Interaction:** tapping any ayah opens a small menu — Play audio, Meanings,
Tafsir, Asbab, Commands/Prohibitions, I'rab (in that order). Nothing opens
all at once.

**Audio:** Sheikh Mahmoud Ali Al-Banna, Hafs 'an 'Asim, Murattal, verse by
verse with highlighting and auto-advance. Per-ayah files (verified 200 OK):
`https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018NNN.mp3`.
Fallback full-surah file: `https://server8.mp3quran.net/bna/018.mp3`
(alt: `https://cdn.mp3quran.net/audio/mahmoud-banna/r1/018.mp3`, verified 200 OK,
33 MB). Player: play/pause, next/prev verse, repeat, speed, download once
for offline listening.

**Design:** dark green `#06231B`, gold `#C9A227`, cream `#F7F1E3` for reading,
Amiri for Quran text, Tajawal for UI, gold Islamic corner ornaments like the
book cover. Splash = the book cover; launcher icon = cave with light.

## Sources (Kahf-only extracts — the books themselves are NOT included)

- Quran text (Uthmani) + Sahih International translation — AlQuran Cloud API
- Tafsir: **Tafsir al-Muyassar** (Arabic) + concise English rendering of it
- Meanings: **Gharib Al-Quran** by Al-Khudairi + **Al-Muyassar fi Al-Gharib**
- I'rab: **Al-I'rab Al-Muyassar** + **Al-Jadwal fi I'rab Al-Quran**
- Asbab: **Asbab al-Nuzul** by Al-Wahidi — only what is authentically established
- Root search: **Mufradat Alfaz Al-Quran** by Al-Raghib Al-Asfahani
- NOT in v1 (deliberately): full Qira'at encyclopaedia, full Ahkam Al-Quran
  books, large dictionaries (Lisan Al-Arab, Al-Qamus Al-Muhit).

**Authenticity rule (user instruction, 5 Dec 2026):** everything must match
the Quran and authentic Sunnah only. No weak (da'if) hadith or report is
included. Where no authentic specific report exists, the app says so
explicitly in both languages.

## Project layout

```
lib/
  main.dart            # entry: loads verses.json, starts the app
  app.dart             # theme, AppState (language), shared widgets
  data/models.dart     # Verse model + audio URL helpers
  l10n/strings.dart    # all UI strings, AR + EN
  services/audio_service.dart   # AudioService + Real (audioplayers) + Fake (tests)
  screens/             # splash, home, surah (+ayah menu + player), sections, texts
assets/
  images/cover.png, back_cover.png   # the book covers sent by the user
  fonts/Amiri-*.ttf, Tajawal-*.ttf
  data/verses.json     # all 110 verses, generated (see data-raw/)
data-raw/              # sources + merge inputs (ar/en/taf from AlQuran Cloud,
                       # meanings.json, commands.json, range_*.json)
```

Regenerate the data file after any content change with
`python3 data-raw/merge_verses.py` (it validates all 110 verses).

## Build

Prerequisites: Flutter 3.24.5, Android SDK (API 34).

```sh
export PATH="$HOME/workspace/flutter-sdk/flutter/bin:$PATH"
export ANDROID_HOME=$HOME/Android/Sdk
flutter pub get
flutter analyze
flutter test
flutter build apk --release   # -> build/app/outputs/flutter-apk/app-release.apk
```

Or use GitHub Actions (`.github/workflows/build-apk.yml`): push to `main`,
download the APK artifact from the run. Same pattern as Mo House
(MoAli2134/Masrofat-app).

## GitHub

Intended public repo: **MoAli2134/anwar-al-kahf-app** (name suggested by the
user; creation pending — see the build report: the `gh` CLI in this VM is not
authenticated, so the repo must be created from the signed-in GitHub account
and the project pushed there).

```sh
git init
git add .
git commit -m "Anwar Al-Kahf v1.0.0"
git remote add origin https://github.com/MoAli2134/anwar-al-kahf-app.git
git push -u origin main
```

## Tests

- `test/data_test.dart` — 110 verses complete, no empty fields, i'rab ≥ 2/verse,
  audio URL pattern, Quran spot checks (v1, v90, v110).
- `test/widget_test.dart` — full sweep at 320px in AR and EN: home menu,
  language toggle (all screens), Surah list, tap-ayah menu (6 options),
  audio tap, meanings/asbab dialogs, every section screen to verse 110.
