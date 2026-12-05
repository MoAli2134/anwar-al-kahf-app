import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data/models.dart';
import 'l10n/strings.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';

/// App colours (approved design): dark green, gold, cream for reading.
class AppColors {
  static const Color green = Color(0xFF06231B);
  static const Color greenLight = Color(0xFF0B3D2C);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFE8CE7A);
  static const Color cream = Color(0xFFF7F1E3);
  static const Color ink = Color(0xFF1E2A24);
}

/// App state: language (Arabic default, English toggle switches ALL screens)
/// and the shared audio service. Kept deliberately simple and synchronous so
/// a language change rebuilds the whole widget tree instantly.
class AppState extends ChangeNotifier {
  String _lang = 'ar';
  String get lang => _lang;
  bool get isArabic => _lang == 'ar';
  final AudioService audio;
  List<Verse> verses = [];

  AppState({AudioService? audio}) : audio = audio ?? RealAudioService();

  void setLanguage(String lang) {
    if (lang != _lang && (lang == 'ar' || lang == 'en')) {
      _lang = lang;
      notifyListeners();
    }
  }

  void toggleLanguage() => setLanguage(isArabic ? 'en' : 'ar');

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
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Tajawal',
            scaffoldBackgroundColor: AppColors.cream,
            colorScheme: const ColorScheme.light(
              primary: AppColors.green,
              secondary: AppColors.gold,
              surface: AppColors.cream,
              onPrimary: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              centerTitle: true,
              titleTextStyle: TextStyle(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            cardTheme: CardTheme(
              color: Colors.white,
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
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontFamily: 'Tajawal', color: AppColors.ink),
              bodyLarge: TextStyle(fontFamily: 'Tajawal', color: AppColors.ink),
              titleMedium: TextStyle(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.bold,
                color: AppColors.green,
              ),
            ),
          ),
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
