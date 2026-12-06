import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';
import '../services/icon_service.dart';

/// Settings (v1.1.0): theme picker (4 themes, instant, persisted) and
/// launcher-icon picker (3 variants, persisted, applied via the Android
/// activity aliases). Works together with the AR/EN language toggle.
class SettingsScreen extends StatefulWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('settings')),
        actions: [languageButton(s)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(
            s.t('theme'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 8),
          for (final theme in AppTheme.values)
            Card(
              child: RadioListTile<AppTheme>(
                key: Key('theme_${theme.name}'),
                title: Text(s.t('theme${_themeKey(theme)}'),
                    style: const TextStyle(fontFamily: 'Tajawal')),
                value: theme,
                groupValue: s.theme,
                onChanged: (v) {
                  if (v != null) s.setTheme(v);
                },
              ),
            ),
          const SizedBox(height: 20),
          Text(
            s.t('appIcon'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 8),
          for (final variant in iconVariants)
            Card(
              child: RadioListTile<String>(
                key: Key('icon_${variant['id']}'),
                title: Text(s.t(variant['nameKey']!),
                    style: const TextStyle(fontFamily: 'Tajawal')),
                secondary: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    variant['asset']!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image, size: 48),
                  ),
                ),
                value: variant['id']!,
                groupValue: s.iconVariant,
                onChanged: (v) {
                  if (v != null) s.setIconVariant(v);
                },
              ),
            ),
          const SizedBox(height: 8),
          Text(
            s.t('iconNote'),
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 13),
          ),
          const SizedBox(height: 20),
          Text(
            s.t('chooseReciter'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 8),
          for (final r in reciters)
            Card(
              child: RadioListTile<String>(
                key: Key('settingsReciter_${r.id}'),
                title: Text(s.isArabic ? r.nameAr : r.nameEn,
                    style: const TextStyle(fontFamily: 'Tajawal')),
                subtitle: r.hasPerAyah
                    ? null
                    : Text(s.t('fullSurahOnly'),
                        style: const TextStyle(fontFamily: 'Tajawal', fontSize: 12)),
                value: r.id,
                groupValue: s.audio.reciter.id,
                onChanged: (v) {
                  if (v != null) {
                    s.setReciter(reciters.firstWhere((e) => e.id == v));
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  String _themeKey(AppTheme theme) {
    switch (theme) {
      case AppTheme.deflt:
        return 'Default';
      case AppTheme.light:
        return 'Light';
      case AppTheme.dark:
        return 'Dark';
      case AppTheme.blue:
        return 'Blue';
    }
  }
}
