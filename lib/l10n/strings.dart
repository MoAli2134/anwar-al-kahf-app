/// Bilingual UI strings. Arabic is the default language; English is a full
/// toggle that switches every screen instantly (lesson from Mo House: the
/// language switch must rebuild the whole app, not just the nav bar).
///
/// Accuracy rule (user, 6 Dec 2026): Quran text is verbatim Uthmani from
/// the data file; tafsir texts are verbatim from their named editions;
/// meanings come only from the named references. This file holds only UI
/// wording and the asbab story prose — never Quran or tafsir wording.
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
    'sources': {'ar': 'المصادر', 'en': 'Sources'},
    'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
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
      'ar': 'القراء: محمود علي البنا، محمد صديق المنشاوي، خالد الجليل، حسن صالح',
      'en':
          'Reciters: Mahmoud Ali Al-Banna, Muhammad Siddiq Al-Minshawi, Khaled Al-Jalil, Hassan Saleh'
    },
    'chooseReciter': {'ar': 'اختر القارئ', 'en': 'Choose the reciter'},
    'fullSurahOnly': {
      'ar': 'تشغيل السورة كاملة (لا توجد تلاوة آية آية لهذا القارئ)',
      'en': 'Plays the whole surah (no verse-by-verse audio for this reciter)'
    },
    'chooseForAyah': {'ar': 'ماذا تريد أن ترى لهذه الآية؟', 'en': 'What would you like to see for this verse?'},
    // Asbab: ONE story for the whole surah (v1.1.0). The story below is
    // the well-known narration as reported in tafsir books: Quraysh sent
    // two men to the rabbis of Madinah, who told them to ask the Prophet
    // about three matters; he promised an answer the next day, revelation
    // was delayed for a while, then the surah was revealed. No dates,
    // numbers or names are added beyond that narration.
    'asbabStory': {
      'ar':
          'ذكر أهل التفسير أن قريشًا أرسلت رجلين إلى أحبار اليهود بالمدينة ليسألوهم عن أمر محمد صلى الله عليه وسلم، فأشار عليهم الأحبار أن يسألوه عن ثلاثة أمور: عن فتية كانوا في الدهر الأول، وعن رجل بلغ مشارق الأرض ومغاربها، وعن الروح؛ فإن أخبرهم بذلك فهو نبي. فلما سألوه قال لهم إنه سيخبرهم غدًا، ولم يستثنِ، فتأخر نزول الوحي مدة، ثم نزلت سورة الكهف، وفيها خبر الفتية وخبر ذي القرنين، وجاء فيها النهي عن أن يقول الإنسان لشيء إنه فاعله غدًا إلا أن يشاء الله، وذلك في الآيتين 23 و24 من السورة.',
      'en':
          'The people of tafsir report that Quraysh sent two men to the Jewish rabbis in Madinah to ask them about Muhammad (peace be upon him). The rabbis advised them to ask him about three matters: about some youths who lived in ancient times, about a man who reached the east and the west of the earth, and about the Ruh (the spirit); if he told them about these, then he is a prophet. When they asked him, he said he would tell them tomorrow, without adding "if Allah wills", and revelation was delayed for a while. Then Surah Al-Kahf was revealed, containing the story of the youths and the story of Dhul-Qarnayn, and in it came the prohibition against a person saying about something that he will do it tomorrow except if Allah wills — verses 23 and 24 of the surah.'
    },
    'asbabNote': {
      'ar': 'هذه القصة هي الرواية المشهورة كما ذكرها أهل التفسير في كتبهم.',
      'en':
          'This story is the well-known narration as reported by the people of tafsir in their books.'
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
    'sourcesText': {
      'ar':
          'القرآن الكريم بالنص العثماني والترجمة الإنجليزية (صحيح إنترناشيونال) عبر AlQuran Cloud API. التفسير: ثلاثة مستويات، تفسيران في كل مستوى، بالنص كما ورد في طبعاتها دون تغيير: المختصرات: التفسير الميسر والجلالين؛ المتوسطات: التفسير الوسيط والبغوي؛ المطولات: تفسير القرطبي وتنوير المقباس. الترجمة الإنجليزية الموجزة المصاحبة للتفسير الميسر فقط هي صياغة موجزة بالإنجليزية وليست ترجمة منشورة. ملاحظة: نص التفسير الوسيط غير متوفر في المصدر لبعض الآيات (20، 30، 31، 36، 41، 70، 98، 106) فيُعرض تفسير البغوي مع التنبيه على ذلك، ونص تنوير المقباس غير متوفر في المصدر لآيات السورة فيُعرض تفسير القرطبي مع التنبيه على ذلك، ولا يُملأ أي نقص بكلام من عندنا. المعاني: غريب القرآن للخضيري والميسر في الغريب، مع مفردات ألفاظ القرآن للراغب الأصفهاني مرجعًا للجذر. الإعراب: الإعراب الميسر والجدول في إعراب القرآن — خاص بسورة الكهف فقط. أسباب النزول: القصة المشهورة كما ذكرها أهل التفسير في كتبهم. الصوت: البنا والمنشاوي آية آية عبر EveryAyah، وخالد الجليل وحسن صالح بالسورة الكاملة فقط عبر mp3quran.',
      'en':
          'The Holy Quran in Uthmani script with the Sahih International English translation (via AlQuran Cloud API). Tafsir: three tiers, two tafsirs per tier, quoted exactly as in their editions: concise — Tafsir al-Muyassar and al-Jalalayn; medium — Tafsir al-Waseet and al-Baghawi; long — Tafsir al-Qurtubi and Tanwir al-Miqbas. The concise English text shown with al-Muyassar is only a concise English rendering, not a published translation. Note: the al-Waseet text is unavailable from the source for some verses (20, 30, 31, 36, 41, 70, 98, 106), so al-Baghawi is shown for those verses with a note; the Tanwir al-Miqbas text is unavailable from the source for the verses of this surah, so al-Qurtubi is shown with a note; no gap is ever filled with our own words. Meanings: Gharib Al-Quran by Al-Khudairi and Al-Muyassar fi Al-Gharib, with Mufradat Alfaz Al-Quran by Al-Raghib Al-Asfahani as the root reference. I\'rab: Al-I\'rab Al-Muyassar and Al-Jadwal fi I\'rab Al-Quran — Al-Kahf only. Reasons of revelation: the well-known narration as reported by the people of tafsir in their books. Audio: Al-Banna and Al-Minshawi verse by verse via EveryAyah; Khaled Al-Jalil and Hassan Saleh full-surah only via mp3quran.'
    },
    'tapHint': {
      'ar': 'اضغط على أي آية — أو اضغط مطولًا — لاختيار ما تريد رؤيته لها',
      'en': 'Tap any verse — or long-press it — to choose what to see for it'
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
    // Mushaf view
    'mushafView': {'ar': 'عرض المصحف', 'en': 'Mushaf view'},
    'listView': {'ar': 'عرض القائمة', 'en': 'List view'},
    'juz': {'ar': 'الجزء الخامس عشر', 'en': 'Juz 15'},
    'hizb': {'ar': 'الحزب ٣٠', 'en': 'Hizb 30'},
    'page': {'ar': 'الصفحة', 'en': 'Page'},
    'goToPage': {'ar': 'انتقل إلى صفحة', 'en': 'Go to page'},
    // Tafsir tiers
    'tierConcise': {'ar': 'المختصرات', 'en': 'Concise'},
    'tierMedium': {'ar': 'المتوسطات', 'en': 'Medium'},
    'tierLong': {'ar': 'المطولات', 'en': 'Long'},
    'tafsirUnavailable': {
      'ar': 'نص هذا التفسير غير متوفر في المصدر لهذه الآية، ويُعرض التفسير الآخر في المستوى نفسه.',
      'en':
          'This tafsir text is unavailable from the source for this verse; the other tafsir in the same tier is shown instead.'
    },
    'arabicOnly': {'ar': 'النص بالعربية فقط', 'en': 'Arabic text only'},
    'englishRendering': {
      'ar': 'صياغة موجزة بالإنجليزية (وليست ترجمة منشورة)',
      'en': 'Concise English rendering (not a published translation)'
    },
    // User additions
    'myAddition': {'ar': 'من إضافتي', 'en': 'My addition'},
    'addNote': {'ar': 'أضف من عندك', 'en': 'Add my note'},
    'addEntry': {'ar': 'إضافة', 'en': 'Add'},
    'noteType': {'ar': 'نوع الإضافة', 'en': 'Entry type'},
    'typeMeaning': {'ar': 'معنى كلمة', 'en': 'Word meaning'},
    'typeTafsir': {'ar': 'ملاحظة تفسيرية', 'en': 'Tafsir note'},
    'typeCommand': {'ar': 'أمر أو نهي', 'en': 'Command / prohibition'},
    'typeIrab': {'ar': 'ملاحظة إعرابية', 'en': 'I\'rab note'},
    'typeNote': {'ar': 'ملاحظة عامة', 'en': 'General note'},
    'noteTextAr': {'ar': 'النص بالعربية', 'en': 'Text in Arabic'},
    'noteTextEn': {'ar': 'النص بالإنجليزية (اختياري)', 'en': 'Text in English (optional)'},
    'noteWord': {'ar': 'الكلمة', 'en': 'Word'},
    'pickVerse': {'ar': 'اختر الآية', 'en': 'Choose the verse'},
    'save': {'ar': 'حفظ', 'en': 'Save'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
    'edit': {'ar': 'تعديل', 'en': 'Edit'},
    'delete': {'ar': 'حذف', 'en': 'Delete'},
    'deleteConfirm': {'ar': 'هل تريد حذف هذه الإضافة؟', 'en': 'Delete this addition?'},
    'close': {'ar': 'إغلاق', 'en': 'Close'},
    // Themes & icon
    'theme': {'ar': 'المظهر', 'en': 'Theme'},
    'themeDefault': {'ar': 'الافتراضي (أخضر وذهبي)', 'en': 'Default (green & gold)'},
    'themeLight': {'ar': 'فاتح', 'en': 'Light'},
    'themeDark': {'ar': 'داكن', 'en': 'Dark'},
    'themeBlue': {'ar': 'أزرق', 'en': 'Blue'},
    'appIcon': {'ar': 'أيقونة التطبيق', 'en': 'App icon'},
    'iconDefault': {'ar': 'ذهبي على أخضر', 'en': 'Gold on green'},
    'iconCream': {'ar': 'أخضر على بيج', 'en': 'Green on cream'},
    'iconGold': {'ar': 'ذهبي فقط', 'en': 'Gold only'},
    'iconNote': {
      'ar': 'يتغير شكل الأيقونة على الشاشة الرئيسية عند اختيارها.',
      'en': 'The home-screen icon changes when you pick one.'
    },
  };

  static String get(String key, String lang) =>
      _s[key]?[lang] ?? _s[key]?['en'] ?? key;
}
