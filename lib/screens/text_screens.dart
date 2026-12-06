import 'package:flutter/material.dart';
import '../app.dart';

enum TextKind { intro, conclusion, sources }

/// Static text screens: intro, conclusion and the sources list.
/// (v1.1.0: the Notes & Corrections section was deleted entirely.)
/// Cover images are shown whole with BoxFit.contain — no cropped edges.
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
      case TextKind.sources:
        return 'sources';
    }
  }

  /// A full image, uncropped, on a matching background.
  Widget _fullImage(String asset) {
    return Container(
      color: AppColors.green,
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: 0.774, // cover / back-cover ratio
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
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
          if (kind == TextKind.intro) _fullImage('assets/images/cover.png'),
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
            _fullImage('assets/images/back_cover.png'),
          ],
        ],
      ),
    );
  }
}
