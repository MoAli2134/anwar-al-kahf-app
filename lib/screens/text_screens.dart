import 'package:flutter/material.dart';
import '../app.dart';

enum TextKind { intro, conclusion, notes, sources }

/// Static text screens: intro, conclusion, the seven corrections,
/// and the sources list.
class TextScreen extends StatelessWidget {
  final AppState state;
  final TextKind kind;
  const TextScreen({super.key, required this.state, required this.kind});

  String get _key {
    switch (kind) {
      case TextKind.intro:
        return 'intro';
      case TextKind.conclusion:
        return 'conclusion';
      case TextKind.notes:
        return 'notes';
      case TextKind.sources:
        return 'sources';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t(_key)),
        actions: [languageButton(s)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (kind == TextKind.intro)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/cover.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          if (kind == TextKind.intro) const SizedBox(height: 16),
          if (kind == TextKind.intro || kind == TextKind.conclusion)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  s.t(kind == TextKind.intro ? 'introText' : 'conclusionText'),
                  style: const TextStyle(fontFamily: 'Tajawal', fontSize: 17, height: 1.7),
                ),
              ),
            ),
          if (kind == TextKind.notes)
            ...List.generate(7, (i) {
              final key = 'correction${i + 1}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.t(key),
                          style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          if (kind == TextKind.sources)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  s.t('sourcesText'),
                  style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, height: 1.7),
                ),
              ),
            ),
          if (kind == TextKind.conclusion) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/back_cover.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
