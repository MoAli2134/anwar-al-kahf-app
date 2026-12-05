/// Bilingual UI strings. Arabic is the default language; English is a full
/// toggle that switches every screen instantly (lesson from Mo House: the
/// language switch must rebuild the whole app, not just the nav bar).
class AppStrings {
  static const Map<String, Map<String, String>> _s = {
    'appTitle': {'ar': 'أنوار الكهف', 'en': 'Anwar Al-Kahf'},
    'appSubtitle': {
      'ar': 'رحلة تدبر في سورة الكهف',
      'en': 'A journey of reflection through Surah Al-Kahf'
    },
    'intro': {'ar': 'المقدمة', 'en': 'Introduction'},
    'surah': {'ar': 'السورة', 'en': 'The Surah'},
    'asbab': {'ar': 'أسباب النزول', 'en': 'Reasons of Revelation'},
    'meanings': {'ar': 'معاني الكلمات', 'en': 'Word Meanings'},
    'tafsir': {'ar': 'التفسير', 'en': 'Tafsir'},
    'commands': {'ar': 'الأوامر والنواهي', 'en': 'Commands & Prohibitions'},
    'irab': {'ar': 'الإعراب', 'en': "I'rab (Grammar)"},
    'conclusion': {'ar': 'الخاتمة', 'en': 'Conclusion'},
    'notes': {'ar': 'تنبيهات وتصحيحات', 'en': 'Notes & Corrections'},
    'sources': {'ar': 'المصادر', 'en': 'Sources'},
    'search': {'ar': 'ابحث في الآيات والمعاني…', 'en': 'Search verses and meanings…'},
    'ayah': {'ar': 'الآية', 'en': 'Verse'},
    'playAudio': {'ar': 'تشغيل الصوت', 'en': 'Play audio'},
    'pause': {'ar': 'إيقاف مؤقت', 'en': 'Pause'},
    'resume': {'ar': 'استئناف', 'en': 'Resume'},
    'next': {'ar': 'التالية', 'en': 'Next'},
    'previous': {'ar': 'السابقة', 'en': 'Previous'},
    'repeat': {'ar': 'تكرار', 'en': 'Repeat'},
    'speed': {'ar': 'السرعة', 'en': 'Speed'},
    'download': {'ar': 'تحميل للاستماع دون إنترنت', 'en': 'Download for offline listening'},
    'downloaded': {'ar': 'تم التحميل — يعمل دون إنترنت', 'en': 'Downloaded — works offline'},
    'downloading': {'ar': 'جار التحميل…', 'en': 'Downloading…'},
    'reciter': {
      'ar': 'بصوت الشيخ محمود علي البنا — حفص عن عاصم، مرتل',
      'en': "Recited by Sheikh Mahmoud Ali Al-Banna — Hafs 'an 'Asim, Murattal"
    },
    'chooseForAyah': {'ar': 'ماذا تريد أن ترى لهذه الآية؟', 'en': 'What would you like to see for this verse?'},
    'noAsbab': {
      'ar': 'لم يثبت سبب نزول خاص صحيح لهذه الآية.',
      'en': 'No authentic specific report is established for this verse.'
    },
    'noCommand': {
      'ar': 'لا يوجد أمر مباشر في هذه الآية.',
      'en': 'No direct command in this verse.'
    },
    'noMeanings': {
      'ar': 'لا توجد كلمة غريبة مسجلة لهذه الآية في استخراجات المجلس.',
      'en': "No word-meaning entry is recorded for this verse in the circle's extraction."
    },
    'asbabIntro': {
      'ar':
          'سورة الكهف سورة مكية، عدد آياتها 110. أما أسباب النزول الخاصة بآياتها فلا يثبت لها سبب خاص صحيح بسند متصل؛ فالقصة المشهورة عن سؤال قريش عن أصحاب الكهف وذي القرنين تُذكر في كتب التفسير، لكنها ليست حديثا صحيحا بسند متصل، ولذلك لا نعرضها هنا كخبر ثابت، التزاما بمنهج التحقق. ومن ثم فكل آية في هذا القسم مكتوب تحتها: لم يثبت سبب نزول خاص صحيح.',
      'en':
          'Surah Al-Kahf is a Makki surah of 110 verses. As for specific reasons of revelation for its verses, no authentic specific report with a connected, sound chain is established; the well-known story about Quraysh asking about the People of the Cave and Dhul-Qarnayn is mentioned in tafsir books, but it is not an authentic hadith with a connected chain, so it is not presented here as an established report. Every verse in this section therefore states: no authentic specific report is established.'
    },
    'introText': {
      'ar':
          'الحمد لله الذي أنزل على عبده الكتاب ولم يجعل له عوجا. هذا التطبيق رحلة تدبر إيمانية في أعماق سورة الكهف، نبين فيها معاني كلماتها بدقة، ونستخرج أوامرها ونواهيها للتطبيق العملي، ونتوقف عند العبر والدروس من قصصها الخالدة، على منهج أهل السنة والجماعة.',
      'en':
          'All praise is due to Allah, who sent down the Book to His servant and made no crookedness in it. This app is a journey of faithful reflection into the depths of Surah Al-Kahf: we explain the meanings of its words precisely, draw out its commands and prohibitions for practical application, and pause at the lessons of its timeless stories, upon the methodology of Ahl al-Sunnah wal-Jama\'ah.'
    },
    'conclusionText': {
      'ar':
          'نسأل الله أن يجعل القرآن ربيع قلوبنا، ونور صدورنا، وأن يرزقنا العمل بما فيه، وأن يثبتنا على الحق حتى نلقاه، وأن يجعل هذا العمل خالصا لوجهه الكريم.',
      'en':
          'We ask Allah to make the Quran the spring of our hearts and the light of our chests, to grant us action by what is in it, to keep us firm upon the truth until we meet Him, and to make this work sincerely for His noble Face.'
    },
    'correction1': {
      'ar':
          'قول «يا أيها الذين آمنوا لا تسألوا عن أشياء» من سورة المائدة آية 101، وليس من الكهف. والنهي الوارد في الكهف هو: «فلا تمار فيهم إلا مراء ظاهرا ولا تستفت فيهم منهم أحدا» آية 22.',
      'en':
          '"O you who believe, do not ask about things" is from Surah al-Ma\'idah, verse 101, not from Al-Kahf. The prohibition in Al-Kahf is: "Do not argue about them except with an obvious argument, and do not ask any of them about them" (verse 22).'
    },
    'correction2': {
      'ar':
          'قول «فلا يأمن مكر الله إلا القوم الخاسرون» من سورة الأعراف آية 99، وليس من الكهف. والمعنى نفسه في الكهف في الآيات 103-105 عن الأخسرين أعمالا.',
      'en':
          '"None feel secure from Allah\'s plan except the losing people" is from Surah al-A\'raf, verse 99, not from Al-Kahf. The same meaning appears in Al-Kahf, verses 103-105, about those greatest in loss by their deeds.'
    },
    'correction3': {
      'ar': 'اللبث في الكهف 309 سنة، آية 25: «ثلاث مائة سنين وازدادوا تسعا».',
      'en': 'The stay in the cave was 309 years — verse 25: "three hundred years, adding nine".'
    },
    'correction4': {
      'ar':
          'قوله «الذي يراك حين تقوم» من سورة الشعراء 218-219. وفي الكهف مراقبة الله في آية 26: «أبصر به وأسمع»، وفي آية 49 في كتاب الأعمال.',
      'en':
          '"Who sees you when you stand" is from Surah ash-Shu\'ara\', verses 218-219. In Al-Kahf, Allah\'s watchfulness is in verse 26 ("How perfect is His sight and hearing") and verse 49 (the record of deeds).'
    },
    'correction5': {
      'ar':
          'قصة الرجلين الآيات 32-44: سبب هلاك الجنة في النص هو الكبر والشرك وإنكار البعث ونسبة النعمة للنفس، ولم يذكر النص أنه منع الصدقة والإنفاق بعينه. الإنفاق والصدقة فضيلة عامة في الإسلام، لكن لا تنسب للقصة ما ليس فيها.',
      'en':
          'The story of the two men (verses 32-44): the cause of the garden\'s ruin in the text is pride, shirk, denial of the Hour, and attributing the blessing to himself; the text does not say he withheld charity as such. Giving and charity are general virtues in Islam, but they should not be attributed to this story beyond what the text says.'
    },
    'correction6': {
      'ar': 'قول «كانوا من علية القوم» لم يرد في القرآن؛ ووصفهم في القرآن: «إنهم فتية آمنوا بربهم» آية 13.',
      'en':
          'The claim that they were "from the elite of the people" is not in the Quran; their description in the Quran is: "Indeed, they were youths who believed in their Lord" (verse 13).'
    },
    'correction7': {
      'ar':
          'الشورى في قصة ذي القرنين: الآية 95 «فأعينوني بقوة» تدل على التعاون وطلب العون في الخير، وليست نصا صريحا بلفظ الشورى.',
      'en':
          'Consultation in the story of Dhul-Qarnayn: verse 95, "Help me with strength", indicates cooperation and seeking help in good — it is not an explicit text using the word shura.'
    },
    'sourcesText': {
      'ar':
          'القرآن الكريم بالنص العثماني والترجمة الإنجليزية (صحيح إنترناشيونال) عبر AlQuran Cloud API. التفسير المختصر: التفسير الميسر. المعاني: غريب القرآن للخضيري والميسر في الغريب — خاص بسورة الكهف فقط. الإعراب: الإعراب الميسر والجدول في إعراب القرآن — خاص بسورة الكهف فقط. أسباب النزول: أسباب النزول للواحدي — خاص بسورة الكهف فقط، ولا يعرض إلا ما ثبت صحيحا. البحث بالجذر: مفردات ألفاظ القرآن للراغب الأصفهاني — خاص بكلمات الكهف فقط. الصوت: الشيخ محمود علي البنا، حفص عن عاصم، مرتل، عبر EveryAyah (ملف لكل آية) مع ملف السورة الكاملة من mp3quran كاحتياطي.',
      'en':
          'The Holy Quran in Uthmani script with the Sahih International English translation (via AlQuran Cloud API). Concise tafsir: Tafsir al-Muyassar. Meanings: Gharib Al-Quran by Al-Khudairi and Al-Muyassar fi Al-Gharib — Al-Kahf only. I\'rab: Al-I\'rab Al-Muyassar and Al-Jadwal fi I\'rab Al-Quran — Al-Kahf only. Asbab: Asbab al-Nuzul by Al-Wahidi — Al-Kahf only, presenting only what is authentically established. Root search: Mufradat Alfaz Al-Quran by Al-Raghib Al-Asfahani — Al-Kahf words only. Audio: Sheikh Mahmoud Ali Al-Banna, Hafs \'an \'Asim, Murattal, via EveryAyah (one file per verse), with the full-surah file from mp3quran as fallback.'
    },
    'tapHint': {
      'ar': 'اضغط على أي آية لاختيار ما تريد رؤيته لها',
      'en': 'Tap any verse to choose what to see for it'
    },
    'playFullSurah': {'ar': 'تشغيل السورة كاملة', 'en': 'Play the whole surah'},
    'allVerses': {'ar': 'كل الآيات', 'en': 'All verses'},
    'word': {'ar': 'الكلمة', 'en': 'Word'},
    'meaning': {'ar': 'المعنى', 'en': 'Meaning'},
    'rootSearch': {'ar': 'البحث بالجذر', 'en': 'Root search'},
    'rootSearchHint': {
      'ar': 'اكتب جذر كلمة من كلمات الكهف لترى معناها من مفردات الراغب',
      'en': 'Type a root of a word from Al-Kahf to see its meaning from Al-Raghib\'s Mufradat'
    },
    'noResults': {'ar': 'لا توجد نتائج', 'en': 'No results'},
    'language': {'ar': 'اللغة', 'en': 'Language'},
    'backCover': {'ar': 'الغلاف الخلفي', 'en': 'Back cover'},
  };

  static String get(String key, String lang) =>
      _s[key]?[lang] ?? _s[key]?['en'] ?? key;
}
