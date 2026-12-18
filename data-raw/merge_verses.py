#!/usr/bin/env python3
"""Regenerate assets/data/verses.json for Anwar Al-Kahf v1.2.0.

Inputs (data-raw/):
  ar.json, en.json, taf.json  — AlQuran Cloud: Surah 18, Uthmani Arabic,
                                 Sahih International English, Tafsir al-Muyassar
  taf_jalalayn.json, taf_waseet.json, taf_baghawi.json,
  taf_qurtubi.json — AlQuran Cloud tafsir editions
  meanings.json                — circle's word meanings, organised by verse
  commands.json                — circle's commands/prohibitions, by verse
  range_1_28 / 29_55 / 56_82 / 83_110.json
                               — English tafsir rendering + key-word i'rab
Outputs per verse: Uthmani text, English translation, Mushaf page (293-304),
  tafsir in three tiers (Muyassar + Jalalayn / Waseet + Baghawi /
  Qurtubi only), meanings with source labels, commands, i'rab.

Accuracy rule (user, 6 Dec 2026): tafsir texts are copied VERBATIM from
their editions — never paraphrased, never filled in. Empty content is
removed entirely (user: "الفاضي بلاش منه خالص"): an edition with no
text for a verse is simply not offered for that verse, and no gap note
is shown anywhere in the app.
  * ar.waseet is empty for ayahs 20, 30, 31, 36, 41, 70, 98, 106
    (AlQuran Cloud returns only "\\n") — kept empty; the app offers
    only al-Baghawi for those verses.
  * ar.miqbas is empty for ALL 110 ayahs from AlQuran Cloud, so
    Tanwir al-Miqbas was removed from the app entirely (taf_miqbas.json
    is no longer loaded) — the long tier is al-Qurtubi only.
  * No combined-passage issue in the four remaining editions (verified
    6 Dec 2026: ayahs 2!=3 and 23!=24 in every edition).
The existing TAFSIR_SPLIT override for ar.muyassar (ayahs 2-3, 23-24)
is preserved: direct extracts from the same passage, nothing reworded.
v1.2.0: Mohamed's own eight additions (from his 18 Dec 2026 screenshots,
where he had added them himself in the app — four first, then four more
the same day with "ضيف") are baked into the commands data verbatim,
including his line breaks, flagged "mine": true, and shown in the app
in a distinct colour labelled من إضافتي. They are his additions, not
the circle's original entries, and no English rendering is invented for
them (the app shows his Arabic text in both languages). The app removes
the matching local user notes on first run so they do not appear twice.
Validates: 110 verses, no empty Arabic/English/Muyassar tafsir,
i'rab >= 2 per verse, Mohamed's additions present exactly once each.
Run from the project root:  python3 data-raw/merge_verses.py
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
D = HERE + "/"


def load(name):
    with open(D + name, encoding="utf-8") as f:
        return json.load(f)


# The AlQuran Cloud ar.muyassar edition assigns ONE combined passage to
# ayahs 2-3 and to ayahs 23-24. The printed al-Muyassar repeats the whole
# passage under ayah 3, and splits 23/24 at "إلا أن تعلق قولك بالمشيئة"
# (verified against quran-tafsir.net's al-Muyassar, 5 Dec 2026). For a
# per-ayah app each ayah gets only the part about itself: direct extracts
# from the same passage, nothing invented or reworded.
TAFSIR_SPLIT = {
    3: ("يقيمون في هذا النعيم لا يفارقونه أبدًا.",
        "They will remain in this bliss forever, never leaving it."),
    23: ("ولا تقولنَّ لشيء تعزم على فعله: إني فاعل ذلك الشيء غدًا إلا أن "
         "تُعَلِّق قولك بالمشيئة، فتقول: إن شاء الله.",
         "And do not say of anything you resolve to do: Indeed, I will do "
         "that thing tomorrow, unless you attach your statement to the "
         "will of Allah, saying: If Allah wills."),
    24: ("إلا أن تُعَلِّق قولك بالمشيئة، فتقول: إن شاء الله. واذكر ربك عند "
         "النسيان بقول: إن شاء الله، وكلما نسيت فاذكر الله؛ فإن ذِكْرَ الله "
         "يُذهِب النسيان، وقل: عسى أن يهديني ربي لأقرب الطرق الموصلة إلى "
         "الهدى والرشاد.",
         "Unless you attach your statement to the will of Allah, saying: "
         "If Allah wills. And remember your Lord when you forget, saying: "
         "If Allah wills, and whenever you forget, remember Allah, for the "
         "remembrance of Allah removes forgetfulness; and say: Perhaps my "
         "Lord will guide me to the nearest ways leading to guidance and "
         "right conduct."),
}

# Source label for the v1.0.0 word meanings (circle's extraction from the
# two named references). No new entries are invented in v1.1.0; Mufradat
# Alfaz Al-Quran by Al-Raghib is cited as the root-search reference.
MEANING_SOURCE = "غريب القرآن للخضيري / الميسر في الغريب"

# Mohamed's own additions (v1.2.0), verbatim from his 18 Dec 2026
# screenshots — do not reword. Flagged "mine" in the output so the app
# renders them in a distinct colour labelled من إضافتي. No English
# rendering is invented; the app shows his Arabic text in both languages.
MOHAMED_ADDITIONS = {
    5: "النهي عن الكذب",
    9: "الهجرة من ارض الكفر اذا خيف علي الدين",
    17: "التدبر في ايات الله",
    19: "الطعام الطيب الحلال الوافر",
    # Second batch, same day ("ضيف"). Multi-line entries are single
    # entries with his line breaks kept exactly.
    21: "الندب للاقتداء بهم\nالايمان بان وعد الله حق\nالنهي عن النزاع",
    24: "طلب الهداية من الله",
    26: "النهي عن اتخاذ الاولياء",
    28: "الامر بالدعاء\nالنهي عن اتباع الهوي",
}


def tafsir_map(filename):
    """numberInSurah -> verbatim text ('' when the edition has none)."""
    data = load(filename)["data"]["ayahs"]
    return {a["numberInSurah"]: (a["text"] or "").strip()
            for a in data}


def main():
    ar = {a["numberInSurah"]: (a["text"], a["page"])
          for a in load("ar.json")["data"]["ayahs"]}
    en = {a["numberInSurah"]: a["text"]
          for a in load("en.json")["data"]["ayahs"]}
    taf = {a["numberInSurah"]: a["text"]
           for a in load("taf.json")["data"]["ayahs"]}
    jalalayn = tafsir_map("taf_jalalayn.json")
    waseet = tafsir_map("taf_waseet.json")
    baghawi = tafsir_map("taf_baghawi.json")
    qurtubi = tafsir_map("taf_qurtubi.json")
    meanings = load("meanings.json")["meanings"]
    cmds = load("commands.json")["items"]
    ranges = {}
    for fn in ("range_1_28.json", "range_29_55.json",
               "range_56_82.json", "range_83_110.json"):
        for v in load(fn)["verses"]:
            ranges[v["ayah"]] = v

    bism = "بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ "
    verses = []
    for n in range(1, 111):
        txt, page = ar[n]
        if n == 1:
            assert txt.startswith(bism), "ayah 1 bismillah prefix missing"
            txt = txt[len(bism):]
        vs = ranges[n]
        tafsir_ar = taf[n]
        tafsir_en = vs["tafsirEn"]
        if n in TAFSIR_SPLIT:
            tafsir_ar, tafsir_en = TAFSIR_SPLIT[n]
        verses.append({
            "n": n, "ar": txt, "en": en[n], "page": page,
            "tafsirAr": tafsir_ar, "tafsirEn": tafsir_en,
            "tafsirJalalayn": jalalayn.get(n, ""),
            "tafsirWaseet": waseet.get(n, ""),
            "tafsirBaghawi": baghawi.get(n, ""),
            "tafsirQurtubi": qurtubi.get(n, ""),
            "meanings": [
                {**m, "src": MEANING_SOURCE}
                for m in meanings.get(str(n), [])
            ],
            "commands": [{"ar": c["ar"], "en": c["en"]}
                         for c in cmds if n in c["ayahs"]]
                        + ([{"ar": MOHAMED_ADDITIONS[n], "en": "",
                             "mine": True}]
                           if n in MOHAMED_ADDITIONS else []),
            "irab": vs["irab"],
        })

    out = {"surah": "Al-Kahf", "number": 18, "versesCount": 110,
           "reciter": "Mahmoud Ali Al-Banna",
           "riwaya": "Hafs 'an 'Asim, Murattal", "verses": verses}
    target = os.path.join(ROOT, "assets/data/verses.json")
    os.makedirs(os.path.dirname(target), exist_ok=True)
    with open(target, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)

    # Validation
    problems = []
    for v in verses:
        for field in ("ar", "en", "tafsirAr", "tafsirEn"):
            if not v[field].strip():
                problems.append(f"v{v['n']} empty {field}")
        if len(v["irab"]) < 2:
            problems.append(f"v{v['n']} irab < 2")
        if v["page"] < 293 or v["page"] > 304:
            problems.append(f"v{v['n']} bad page {v['page']}")
    for n, text in MOHAMED_ADDITIONS.items():
        mine = [c for c in verses[n - 1]["commands"] if c.get("mine")]
        if len(mine) != 1 or mine[0]["ar"] != text:
            problems.append(f"v{n} Mohamed addition missing/duplicated")
    if sum(1 for v in verses for c in v["commands"] if c.get("mine")) != 8:
        problems.append("Mohamed additions count != 8")
    if problems:
        print("FAILED:", problems)
        sys.exit(1)
    print(f"OK: {len(verses)} verses written to {target}")
    print("meanings words:", sum(len(v["meanings"]) for v in verses),
          "| commands:", sum(len(v["commands"]) for v in verses))
    print("pages:", {p: sum(1 for v in verses if v["page"] == p)
                     for p in range(293, 305)})
    print("waseet empty:",
          [v["n"] for v in verses if not v["tafsirWaseet"]])


if __name__ == "__main__":
    main()
