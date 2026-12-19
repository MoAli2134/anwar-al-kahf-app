import 'package:flutter/material.dart';
import '../app.dart';

/// Asbab al-Nuzul (v1.1.0): ONE page for the whole surah telling the
/// complete famous story of its revelation as reported in tafsir books.
/// No per-verse asbab text anywhere in the app.
class AsbabScreen extends StatelessWidget {
  final AppState state;
  const AsbabScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    // Verses 23-24, rendered verbatim from the loaded data.
    final v23 = s.verses.where((v) => v.n == 23).firstOrNull;
    final v24 = s.verses.where((v) => v.n == 24).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('asbab')),
        actions: [languageButton(s)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          sectionHeader(context, s.t('asbab'), s.t('appTitle')),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                s.t('asbabStory'),
                style: const TextStyle(
                    fontFamily: 'Tajawal', fontSize: 17, height: 1.9),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (v23 != null && v24 != null)
            Card(
              color: AppColors.goldLight.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${s.t('ayah')} 23–24',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.bold,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${v23.ar.trim()} ${v24.ar.trim()}',
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                          fontFamily: 'ScheherazadeNew',
                          fontSize: 20,
                          height: 2.0),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                s.t('asbabNote'),
                style: const TextStyle(fontFamily: 'Tajawal', fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
