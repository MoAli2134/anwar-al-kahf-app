# أنوار الكهف — Anwar Al-Kahf

A native Flutter Android app (v1.2.2) for studying **Surah Al-Kahf (110 verses)**:
Mushaf-style text, verse-by-verse audio from four reciters, word meanings,
three tiers of tafsir, reasons of revelation, commands & prohibitions, and
i'rab — whole app bilingual **Arabic / English** (Arabic default, EN toggle
switches every screen instantly).

## What is inside (v1.2.2)

| Section (final order) | Content |
|---|---|
| 1. Intro | Short intro (AR + EN) |
| 2. The Surah + audio | Full-page Mushaf (pages 293–304 each fitting the screen exactly like the printed-mushaf reference picture — justified Scheherazade New text filling the page height, no scrolling; swipe to turn; controls hidden until tapped), floral medallion verse markers, ornamented header cartouche and footer frame; list view also available |
| 3. Asbab al-Nuzul | ONE page for the whole surah: the well-known narration of its revelation as reported in tafsir books |
| 4. Word meanings | 105 word entries across 74 verses (circle's extraction), each with its source label; verses with none are skipped |
| 5. Tafsir | Three tiers, two tafsirs each (see below); Arabic verbatim, plus the concise English rendering of al-Muyassar |
| 6. Commands & Prohibitions | 70 entries across 60 verses: 62 circle entries + Mohamed's 8 additions baked in, coloured and labelled "من إضافتي" (vv 5, 9, 17, 19, 21, 24, 26, 28); verses with none are skipped |
| 7. I'rab | 2–4 key words per verse, all 110 verses |
| 8. Conclusion | Short conclusion (AR + EN) |
| + Sources | Full source list |
| + Settings | Themes (4) and launcher-icon picker (3 variants) + reciter choice |

**Interaction:** tapping — or long-pressing — any ayah opens a small menu:
Play audio, Meanings, Tafsir, Asbab, Commands/Prohibitions, I'rab, Add my
note. Long-press works in the continuous Mushaf text (scrolling never opens
the menu by accident). Nothing opens all at once.

**Audio — 4 reciters** (default Mahmoud Ali Al-Banna), picker in the Surah
screen and in Settings. The choice applies to verse playback, play-full-surah
and download (download gets the chosen reciter's full-surah file):

| Reciter | Per-ayah | Full-surah |
|---|---|---|
| Mahmoud Ali Al-Banna | `https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/018NNN.mp3` (verified 200 OK) | `https://cdn.mp3quran.net/audio/mahmoud-banna/r1/018.mp3` (alt `https://server8.mp3quran.net/bna/018.mp3`) |
| Muhammad Siddiq Al-Minshawi | `https://everyayah.com/data/Menshawi_32kbps/018NNN.mp3` (verified 200 OK, note spelling *Menshawi*) | `https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/018.mp3` |
| Khaled Al-Jalil | — (no per-ayah file exists; EveryAyah candidates returned 404) | `https://cdn.mp3quran.net/audio/khalid-jalil/r1/018.mp3` — plays the **whole surah**, labelled honestly as "تشغيل السورة كاملة" |
| Hassan Saleh | — (no per-ayah file exists; EveryAyah candidates returned 404) | `https://cdn.mp3quran.net/audio/hassan-saleh/r1/018.mp3` — same, whole surah only |

Player: play/pause, next/prev verse (disabled in full-surah mode), repeat,
speed, download once for offline listening.

**Design:** dark green `#06231B`, gold `#C9A227`, cream `#F7F1E3` for reading,
Amiri for Quran text, Tajawal for UI. Splash = the book cover shown **whole,
uncropped** (BoxFit.contain); the same uncropped rule applies wherever the
cover/back-cover is shown. Launcher icon = professional cave silhouette with
golden light, gold on dark green (redesigned in v1.1.0, checked at 48dp).

**Themes (Settings → المظهر / Theme, instant, persisted):** Default (dark
green + gold + cream), Light (cream, dark-green text), Dark (deep dark, gold
text), Blue (deep blue). The Mushaf page stays cream in every theme so the
Quran text keeps its contrast. Themes work together with the AR/EN toggle.

**Launcher icon (Settings → الأيقونة):** 3 variants — gold on dark green
(default), green on cream, monochrome gold — implemented with Android
activity-aliases toggled via a platform channel; the choice persists.

**My additions (من إضافتي):** the user can add his own entries — from the
add button on **every ayah card** in the Meanings / Tafsir / Commands /
I'rab sections (opens the dialog for that verse with the section's type
pre-selected), from the "Add" button on any section screen (pick a verse,
pick a type: meaning / tafsir note / command / i'rab / general note), from
the ayah menu ("Add my note" for that verse), or from an ayah detail dialog
— in Arabic with optional English. **Multiple entries per verse + type are
supported.** Entries are stored locally on the phone (shared_preferences,
key `user_notes_v1`) and survive restarts and updates; they are always
shown in a coloured box distinctly labelled "من إضافتي / My addition"
(all 4 themes) and can be edited or deleted. They are never presented as
tafsir or as Quran/Sunnah. Mohamed's eight additions of 18 Dec 2026 (vv 5,
9, 17, 19, 21, 24, 26, 28) are baked into the data itself, verbatim
(including his line breaks), flagged `mine`, and shown the same coloured
way; on first run the app removes the identical local copies from his
phone so nothing shows twice — every other local note is left untouched.

## Tafsir — three tiers (v1.1.0)

| Tier | Tafsirs |
|---|---|
| المختصرات (Concise) | Tafsir al-Muyassar + Tafsir al-Jalalayn |
| المتوسطات (Medium) | Tafsir al-Waseet + Tafsir al-Baghawi |
| المطولات (Long) | Tafsir al-Qurtubi |

All texts are copied **verbatim** from their editions (AlQuran Cloud,
`https://api.alquran.cloud/v1/surah/18/<edition>`). The concise English text
shown with al-Muyassar is a concise English rendering, not a published
translation; the other four tafsirs are Arabic only, labelled as such.
**Empty content is removed entirely** (user instruction, 6 Dec 2026 —
"الفاضي بلاش منه خالص"): Tanwir al-Miqbas is omitted completely because
AlQuran Cloud returns no text for any verse of this surah, and al-Waseet
is omitted on its 8 blank verses (20, 30, 31, 36, 41, 70, 98, 106), where
only al-Baghawi is offered. No gap note is shown anywhere in the UI.

## Sources (Kahf-only extracts — the books themselves are NOT included)

- Quran text (Uthmani) + Sahih International translation — AlQuran Cloud API
- Tafsir: the five editions above, quoted exactly as in their editions
- Meanings: **Gharib Al-Quran** by Al-Khudairi + **Al-Muyassar fi Al-Gharib**,
  with **Mufradat Alfaz Al-Quran** by Al-Raghib Al-Asfahani as the root
  reference
- I'rab: **Al-I'rab Al-Muyassar** + **Al-Jadwal fi I'rab Al-Quran**
- Asbab: the well-known narration as reported by the people of tafsir in
  their books (Asbab al-Nuzul by Al-Wahidi among them) — no chain grading is
  claimed that was not verified
- Root search: **Mufradat Alfaz Al-Quran** by Al-Raghib Al-Asfahani
- NOT included (deliberately): full Qira'at encyclopaedia, full Ahkam
  Al-Quran books, large dictionaries (Lisan Al-Arab, Al-Qamus Al-Muhit).

**Authenticity rule (user instruction, 6 Dec 2026):** everything strictly
according to the Quran and the Sunnah, with NO distortion, NO change, and NO
addition from Muse. Quran text verbatim Uthmani; tafsir texts copied verbatim
from the named editions — no paraphrasing, no rewording, no summarising that
changes wording, no invented text to fill gaps; word meanings only from the
named references; the asbab story only as narrated in tafsir books, without
adding details, dialogue, or dates not verified; commands only as the circle
extracted them. An edition with no text for a verse is simply not
offered for that verse; no gap note is shown. User-added entries are
the ONLY exception and are always labelled as the user's own addition.

## Asbab change in v1.1.0

The per-verse asbab rule from v1.0.0 ("no authentic specific report is
established" under every verse) is **replaced**: the Asbab section is now ONE
page for the whole surah telling the complete famous story of its revelation
as narrated in tafsir books (the Quraysh asking the Prophet ﷺ about the
People of the Cave, the man who travelled east and west, and the Ruh; the
answer promised for the next day without istithna; revelation delayed a while;
then the surah revealed, with the prohibition in verses 23–24). No per-verse
asbab text exists anywhere in the app anymore. The ayah menu's Asbab option
opens this surah-level story.

## What changed in v1.1.0 (all 9 user edits + follow-ups)

1. Cover shown whole, uncropped, everywhere (splash, intro, conclusion).
2. Mushaf-style Surah view: pages 293–304, continuous Uthmani text, ornate
   verse markers, page navigation + jump-to-page; list view still reachable.
3. Asbab: one surah-level story page (see above); per-verse placeholders
   removed.
4. Meanings: source label per entry; verses with no meaning skipped.
5. Tafsir: three tiers (concise: Muyassar + Jalalayn; medium: Waseet +
   Baghawi; long: Qurtubi only); empty content removed entirely.
6. Commands: verses with no command skipped (56 of 110 listed).
7. Notes & Corrections section **deleted entirely**.
8. User-added entries (see above), stored locally, labelled "من إضافتي".
9. Four reciters (see above); Jalil/Saleh are full-surah only, labelled so.
+ Long-press on an ayah opens the ayah menu (tap still works too).
+ Professional redesigned launcher icon (cave + light, gold on dark green),
  all densities + adaptive icon; icon picker with 3 variants in Settings.
+ Four themes in Settings, instant and persisted, working with AR/EN.
+ Fixed release signing (see below): from v1.1.0 onward, updates install in
  place automatically.

## What changed in v1.2.2 (19 Dec 2026)

Mushaf page visual fix, matched element by element to Mohamed's
printed-mushaf reference picture (page 303):

1. Quran text now set in Scheherazade New (SIL, OFL 1.1; Regular +
   SemiBold in assets/fonts) — much closer to the Madina mushaf look
   than Amiri. Glyph coverage verified against every codepoint in the
   verse text (dagger alif, pause marks, small high waw/ya, open
   tanwin — all present). Verse text in the list view, section cards
   and asbab quote uses it too.
2. Justified text filling the page: font size and line-height factor
   are fitted together so dense pages fill the text-area height at
   printed-mushaf density (factor ~2.0), every line flush to both
   margins; no empty gap before the footer. Opening page 293 caps
   the font and centres.
3. Floral medallion verse-end markers (layered gold petals around
   the Arabic-Indic number, CustomPaint), header cartouche with
   floral ornament ends (juz/hizb right, surah name left, as in the
   picture), and the page number centred in an ornate footer frame
   with book icon and ornament ends. Warm cream page, warm ink.
4. Behaviour unchanged: page fits exactly with no scrolling,
   controls hidden until empty-area tap or floating icon (now small
   cream/gold), verse tap/long-press menu, swipe page turns,
   playback highlighting, floating add button with verse picker.

## What changed in v1.2.1 (18 Dec 2026)

Mushaf page refined to Mohamed's reference picture of a printed page:

1. Each page (293–304) fits the screen exactly — no scrolling right or
   down. The verse font size auto-fits per page and screen size
   (measured text layout, binary search; short pages cap larger, dense
   pages shrink just enough), one-line header cartouche (surah name +
   juz | hizb), Bismillah on page 293, gold verse-end markers,
   centred page-number footer, cream page in every theme.
2. Controls start hidden (clean page). Tapping an empty area of the
   page toggles them; a small floating icon also opens them. Verse
   tap/long-press menu, swipe page turns and playback highlighting
   are unchanged. The controls overlay gained an add button.
3. Floating gold add button (إضافة / Add) on the Meanings, Tafsir,
   Commands & Prohibitions and I'rab screens, always visible while
   scrolling, so an addition can be made for any verse — including
   verses with no card in that section. The add dialog's verse picker
   is now a − / + stepper plus a tappable grid of all 110 verses, type
   pre-selected to the section but changeable; after saving, the
   verse's card is scrolled into view with the entry labelled
   من إضافتي. Per-card add buttons and ayah-menu "Add my note" remain.

## What changed in v1.2.0 (18 Dec 2026)

1. Mohamed's 8 additions baked into Commands & Prohibitions, verbatim and
   coloured + labelled "من إضافتي": v5 النهي عن الكذب; v9 الهجرة من ارض الكفر
   اذا خيف علي الدين; v17 التدبر في ايات الله; v19 الطعام الطيب الحلال الوافر;
   v21 الندب للاقتداء بهم / الايمان بان وعد الله حق / النهي عن النزاع;
   v24 طلب الهداية من الله; v26 النهي عن اتخاذ الاولياء;
   v28 الامر بالدعاء / النهي عن اتباع الهوي
   (multi-line entries keep his line breaks; no English rendering
   invented — shown in Arabic in both languages).
   Migration: matching local user notes are removed on first run so they
   never show twice; all other notes survive.
2. Add/edit button on every ayah card (Commands, Meanings, Tafsir, I'rab)
   opening the add dialog for that verse with the type pre-selected;
   multiple user entries per verse + type; ayah detail dialogs gained the
   same add button. The ayah-menu "Add my note" still works.
3. Full-page Mushaf: the page fills the whole screen edge-to-edge like a
   printed mushaf (larger Amiri, surah/juz/hizb header cartouche,
   page-number footer, correct juz/hizb per page — Juz 16 / Hizb 31 from
   page 302), swipe to turn pages 293–304, tap/long-press ayah menu and
   playback highlighting preserved. Controls (play full surah, reciter,
   download, list toggle, language, page navigation) are a hideable
   overlay, visible by default; hide them for a completely clear page.

## Project layout

```
lib/
  main.dart            # entry: loads verses.json, restores settings, starts the app
  app.dart             # themes, AppState (language/theme/reciter/icon), shared widgets
  data/models.dart     # Verse model (page, tafsir tiers, reciters) + audio URL helpers
  l10n/strings.dart    # all UI strings, AR + EN
  services/
    audio_service.dart        # AudioService + Real (audioplayers) + Fake (tests)
    user_notes_service.dart   # user notes: SharedPrefs store + in-memory (tests)
    settings_service.dart     # persisted theme/reciter/icon choice
    icon_service.dart         # launcher-icon variants via platform channel
  screens/             # splash, home, surah (Mushaf + list + ayah menu + player),
                       # asbab (single story), sections, settings, texts
  widgets/
    tafsir_viewer.dart        # tier + edition picker (only non-empty editions offered)
    add_note_dialog.dart      # add/edit user note dialog + user note card
assets/
  images/cover.png, back_cover.png   # the book covers sent by the user
  images/icon_default.png, icon_cream.png, icon_gold.png  # icon picker previews
  fonts/Amiri-*.ttf, Tajawal-*.ttf
  data/verses.json     # all 110 verses, generated (see data-raw/)
data-raw/              # sources + merge inputs (ar/en/taf/taf_*.json from
                       # AlQuran Cloud, meanings.json, commands.json, range_*.json)
```

Regenerate the data file after any content change with
`python3 data-raw/merge_verses.py` (it validates all 110 verses: no empty
Arabic/English/Muyassar tafsir, i'rab ≥ 2/verse, pages 293–304).

## Release signing (fixed key — automatic updates)

v1.0.0 was signed with the GitHub Actions runner's **temporary debug key**.
v1.1.0 uses a **dedicated release keystore** (same `applicationId`
`com.anwaralkahf.anwar_al_kahf`, `versionCode` 2):

- Keystore file: `android/app/release.keystore` — **never committed
  unencrypted** (in `.gitignore`); an AES-256-encrypted copy is committed
  as `android/app/release.keystore.enc`, and the workflow decrypts it with
  the passphrase from the secret `KEYSTORE_PASSPHRASE`. A backup copy of
  both the keystore and the `.enc` file is kept by the developer off-repo.
- Alias: `anwar`, RSA 2048, valid 10,000 days (6 Dec 2026 → 23 Apr 2054).
- SHA-256 fingerprint:
  `4A:A6:34:E2:C9:91:29:B2:8E:89:13:54:0E:4B:8D:D2:6A:E6:73:88:F7:1D:3B:ED:5C:89:BD:D3:B2:03:42:7C`
- The keystore was re-issued on 6 Dec 2026 before its first use (the first
  generated password was lost in the build session, so a fresh keystore
  with a recorded password replaced it — no APK was ever signed with the
  first one, so nothing is affected).
- `android/app/build.gradle` loads `android/key.properties` and signs the
  `release` buildType with `signingConfig release` (not debug).
- `.github/workflows/build-apk.yml` (Java 17 pinned) decrypts
  `android/app/release.keystore.enc` into `android/app/release.keystore`
  using the secret `KEYSTORE_PASSPHRASE` and writes
  `android/key.properties` from the secrets below. (An earlier
  `KEYSTORE_BASE64` secret was abandoned: its long value was corrupted
  when pasted into GitHub, and the build failed in run #69 with
  "base64: error: invalid input". That secret is no longer used.)

**GitHub secrets the repo owner must create** (Settings → Secrets and
variables → Actions → New repository secret):

| Secret | Value |
|---|---|
| `KEYSTORE_PASSPHRASE` | passphrase that decrypts `release.keystore.enc` |
| `KEY_ALIAS` | `anwar` |
| `KEY_PASSWORD` | the store password (see below) |
| `STORE_PASSWORD` | the store password (same value) |

Note: the keystore is PKCS12, so keytool ignored the separate key password
— the key password IS the store password, and both secrets must hold the
same value. No password is written in any file in this repo.

**One-time uninstall (unavoidable, stated honestly):** the user already
installed v1.0.0 on his phone, and v1.0.0 was signed with the runner's
temporary debug key. The first fixed-key v1.1.0 install therefore still
requires **one uninstall-then-reinstall** (Android rejects a different
signature). From v1.1.0 onward, every later version installs **in place
automatically** — no more uninstalls.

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
(MoAli2134/Masrofat-app). The local Gradle build is known to hang on this
machine; the Actions build is the reliable route.

## GitHub

Public repo: **MoAli2134/anwar-al-kahf-app**.

## Tests

- `test/data_test.dart` — 110 verses complete, no empty fields, i'rab ≥ 2/verse,
  Mushaf pages 293–304, tafsir tier coverage (Jalalayn/Baghawi/Qurtubi 110,
  Waseet 102 with its 8 blanks; Miqbas removed entirely), reciter URL
  patterns (per-ayah only where verified), page ranges cover all 110 verses,
  Quran spot checks (v1, v90, v110).
- `test/widget_test.dart` — 37 widget tests at 320px and 800px in AR and EN:
  cover uncropped, Notes section absent, language toggle (all screens),
  Mushaf pages 293/294, tap + long-press ayah menu, list-view toggle,
  reciter picker (all 4) + per-ayah vs full-surah behaviour, asbab single
  story page, meanings/commands skipping empty verses, tafsir tiers (only
  non-empty editions offered, no gap notes), user-note add/edit/delete (fake
  store), themes (all 4, AR + EN), icon picker (3 variants), narrow-width
  overflow sweep in AR and EN; v1.2.0: baked additions coloured + labelled
  on vv 5/9/17/19, migration dedupe (fake store seeded with the 4
  duplicates + an unrelated note), per-card add button with multiple
  entries per verse, full-page mushaf (pages 293/294, controls hide/show,
  swipe turns page, 320px AR + EN); v1.2.1: controls hidden on entry,
  empty-area tap and floating icon show/hide them, verse tap/long-press
  menu with controls staying hidden, add button in the mushaf overlay,
  floating add button in all four sections (add a command for a verse
  with no card and the card appears scrolled into view, verse picker
  grid reaches vv 1 and 110, 320px AR + EN).
- `test/mushaf_fit_test.dart` — 6 tests with the real Scheherazade
  New/Amiri/Tajawal fonts loaded: pages 293/303/304 fit 320x568,
  360x640 and 390x844 in AR and EN with no scrolling, every verse
  marker on screen, controls hidden, dense pages filling the text
  height at printed-mushaf density, and every non-last line justified
  flush to both margins.
