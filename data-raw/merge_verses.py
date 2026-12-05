#!/usr/bin/env python3
"""Regenerate assets/data/verses.json for Anwar Al-Kahf v1.0.0.

Inputs (data-raw/):
  ar.json, en.json, taf.json  — AlQuran Cloud: Surah 18, Uthmani Arabic,
                                 Sahih International English, Tafsir al-Muyassar
  meanings.json                — circle's word meanings, organised by verse
  commands.json                — circle's commands/prohibitions, by verse
  range_1_28 / 29_55 / 56_82 / 83_110.json
                               — English tafsir rendering + key-word i'rab
Validates: 110 verses, no empty Arabic/English/tafsir, i'rab >= 2 per verse.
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


def main():
    ar = {a["numberInSurah"]: a["text"]
          for a in load("ar.json")["data"]["ayahs"]}
    en = {a["numberInSurah"]: a["text"]
          for a in load("en.json")["data"]["ayahs"]}
    taf = {a["numberInSurah"]: a["text"]
           for a in load("taf.json")["data"]["ayahs"]}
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
        txt = ar[n]
        if n == 1:
            assert txt.startswith(bism), "ayah 1 bismillah prefix missing"
            txt = txt[len(bism):]
        vs = ranges[n]
        tafsir_ar = taf[n]
        tafsir_en = vs["tafsirEn"]
        if n in TAFSIR_SPLIT:
            tafsir_ar, tafsir_en = TAFSIR_SPLIT[n]
        verses.append({
            "n": n, "ar": txt, "en": en[n],
            "tafsirAr": tafsir_ar, "tafsirEn": tafsir_en,
            "meanings": meanings.get(str(n), []),
            "commands": [{"ar": c["ar"], "en": c["en"]}
                         for c in cmds if n in c["ayahs"]],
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
    if problems:
        print("FAILED:", problems)
        sys.exit(1)
    print(f"OK: {len(verses)} verses written to {target}")
    print("meanings words:", sum(len(v["meanings"]) for v in verses),
          "| commands:", sum(len(v["commands"]) for v in verses))


if __name__ == "__main__":
    main()
