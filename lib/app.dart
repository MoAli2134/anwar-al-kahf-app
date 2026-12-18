import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data/models.dart';
import 'l10n/strings.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'services/icon_service.dart';
import 'services/settings_service.dart';
import 'services/user_notes_service.dart';

/// App colours (approved design): dark green, gold, cream for reading.
class AppColors {
  static const Color green = Color(0xFF06231B);
  static const Color greenLight = Color(0xFF0B3D2C);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFE8CE7A);
  static const Color cream = Color(0xFFF7F1E3);
  static const Color ink = Color(0xFF1E2A24);
}

/// Themes (v1.1.0). The Mushaf page itself stays cream in every theme —
/// it is a page, and Quran text must stay readable with good contrast.
enum AppTheme { deflt, light, dark, blue }

class AppThemes {
  static ThemeData themeFor(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return _build(
          scaffold: const Color(0xFFFBF8F1),
          appBar: AppColors.green,
          card: Colors.white,
          text: AppColors.ink,
          subtitle: Colors.black54,
          brightness: Brightness.light,
        );
      case AppTheme.dark:
        return _build(
          scaffold: const Color(0xFF101815),
          appBar: const Color(0xFF06231B),
          card: const Color(0xFF1B2B23),
          text: const Color(0xFFF7F1E3),
          subtitle: const Color(0xFFB9C4B8),
          brightness: Brightness.dark,
        );
      case AppTheme.blue:
        return _build(
          scaffold: const Color(0xFFEAF2F8),
          appBar: const Color(0xFF0B2239),
          card: Colors.white,
          text: const Color(0xFF0B2239),
          subtitle: const Color(0xFF5A6B7A),
          brightness: Brightness.light,
        );
      case AppTheme.deflt:
        return _build(
          scaffold: AppColors.cream,
          appBar: AppColors.green,
          card: Colors.white,
          text: AppColors.ink,
          subtitle: Colors.black54,
          brightness: Brightness.light,
        );
    }
  }

  static ThemeData _build({
    required Color scaffold,
    required Color appBar,
    required Color card,
    required Color text,
    required Color subtitle,
    required Brightness brightness,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Tajawal',
      scaffoldBackgroundColor: scaffold,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.green,
        onPrimary: Colors.white,
        secondary: AppColors.gold,
        onSecondary: AppColors.green,
        error: Colors.red,
        onError: Colors.white,
        surface: card,
        onSurface: text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      cardTheme: CardTheme(
        color: card,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.gold, width: 0.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textTheme: TextTheme(
        bodyMedium: TextStyle(fontFamily: 'Tajawal', color: text),
        bodyLarge: TextStyle(fontFamily: 'Tajawal', color: text),
        titleMedium: const TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.bold,
          color: AppColors.green,
        ),
      ),
    );
  }
}

/// App state: language (Arabic default, English toggle switches ALL
/// screens), theme, reciter, launcher-icon variant and the shared audio
/// + user-notes services. Language, theme, reciter and icon choices
/// persist in shared_preferences and are restored on startup.
class AppState extends ChangeNotifier {
  String _lang = 'ar';
  String get lang => _lang;
  bool get isArabic => _lang == 'ar';
  final AudioService audio;
  final UserNotesStore notes;
  final SettingsStore settings;
  final IconService icons;
  List<Verse> verses = [];
  AppTheme _theme = AppTheme.deflt;
  AppTheme get theme => _theme;
  String _iconVariant = 'default';
  String get iconVariant => _iconVariant;

  AppState({
    AudioService? audio,
    UserNotesStore? notes,
    SettingsStore? settings,
    IconService? icons,
  })  : audio = audio ?? RealAudioService(),
        notes = notes ?? SharedPrefsUserNotesStore(),
        settings = settings ?? SharedPrefsSettingsStore(),
        icons = icons ?? MethodChannelIconService() {
    this.notes.addListener(notifyListeners);
    this.settings.addListener(notifyListeners);
  }

  /// Restore persisted choices (call once before runApp).
  Future<void> init() async {
    await notes.load();
    // v1.2.0: remove local copies of Mohamed's additions that are now
    // baked into the data, so they are not shown twice. Other user
    // notes survive untouched.
    await notes.dedupeBakedAdditions();
    final themeId = settings.getString('theme');
    if (themeId != null) {
      _theme = AppTheme.values.firstWhere(
        (t) => t.name == themeId,
        orElse: () => AppTheme.deflt,
      );
    }
    _iconVariant = settings.getString('icon') ?? 'default';
    final reciterId = settings.getString('reciter');
    if (reciterId != null) {
      final found = reciters.where((r) => r.id == reciterId);
      if (found.isNotEmpty) await audio.setReciter(found.first);
    }
    notifyListeners();
  }

  void setLanguage(String lang) {
    if (lang != _lang && (lang == 'ar' || lang == 'en')) {
      _lang = lang;
      notifyListeners();
    }
  }

  void toggleLanguage() => setLanguage(isArabic ? 'en' : 'ar');

  Future<void> setTheme(AppTheme theme) async {
    _theme = theme;
    await settings.setString('theme', theme.name);
    notifyListeners();
  }

  Future<void> setReciter(Reciter reciter) async {
    await audio.setReciter(reciter);
    await settings.setString('reciter', reciter.id);
    notifyListeners();
  }

  Future<void> setIconVariant(String variant) async {
    _iconVariant = variant;
    await icons.setVariant(variant);
    await settings.setString('icon', variant);
    notifyListeners();
  }

  String t(String key) => AppStrings.get(key, _lang);
}

class AnwarApp extends StatelessWidget {
  final AppState state;
  const AnwarApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final isAr = state.isArabic;
        return MaterialApp(
          title: 'أنوار الكهف',
          debugShowCheckedModeBanner: false,
          locale: Locale(isAr ? 'ar' : 'en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppThemes.themeFor(state.theme),
          home: SplashScreen(state: state),
        );
      },
    );
  }
}

/// Shared helpers for section screens.
Widget sectionHeader(BuildContext context, String title, String subtitle) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: const BoxDecoration(
      color: AppColors.green,
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(18),
        bottomRight: Radius.circular(18),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ],
    ),
  );
}

/// A verse number badge used across screens.
Widget verseBadge(int n) {
  return CircleAvatar(
    radius: 17,
    backgroundColor: AppColors.gold,
    child: Text(
      '$n',
      style: const TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: AppColors.green,
      ),
    ),
  );
}

/// Language toggle button (ع / EN) shown on every AppBar.
Widget languageButton(AppState state) {
  return TextButton(
    onPressed: state.toggleLanguage,
    child: Text(
      state.isArabic ? 'EN' : 'ع',
      style: const TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Colors.white,
      ),
    ),
  );
}

/// Background tint for Mohamed's additions (baked-in entries and his own
/// user entries): clearly coloured in every theme, with readable text.
Color additionTint(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.gold.withOpacity(0.20)
        : AppColors.goldLight.withOpacity(0.35);

/// Text colour on top of [additionTint].
Color additionTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.cream
        : AppColors.ink;

/// Badge marking a user-added entry, always shown distinctly.
Widget myAdditionBadge(BuildContext context, AppState s) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.gold.withOpacity(dark ? 0.35 : 0.25),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.gold),
    ),
    child: Text(
      s.t('myAddition'),
      style: TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: dark ? AppColors.goldLight : AppColors.green,
      ),
    ),
  );
}

/// One of Mohamed's baked-in additions (v1.2.0): coloured background +
/// من إضافتي label, so it is clearly his addition, not a circle entry.
/// No edit/delete — it is part of the app data now; he can still add his
/// own further entries beside it.
Widget bakedAdditionCard(BuildContext context, AppState s, int verse,
    String text) {
  return Container(
    key: Key('bakedAddition_$verse'),
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: additionTint(context),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.gold, width: 0.8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        myAdditionBadge(context, s),
        const SizedBox(height: 6),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 15,
            color: additionTextColor(context),
          ),
        ),
      ],
    ),
  );
}
