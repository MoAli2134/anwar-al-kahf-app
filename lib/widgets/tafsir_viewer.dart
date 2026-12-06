import 'package:flutter/material.dart';
import '../app.dart';
import '../data/models.dart';

/// Tafsir tier + edition picker (v1.1.0): three tiers
/// (المختصرات / المتوسطات / المطولات). Texts are shown verbatim from
/// their editions. Empty content is removed entirely (user, 6 Dec 2026):
/// only editions whose text is non-empty for this verse are offered at
/// all — an empty edition's chip never appears, and no gap note or
/// "not available" message is ever shown. Nothing is ever filled in
/// with our own words.
class TafsirViewer extends StatefulWidget {
  final AppState state;
  final Verse verse;
  const TafsirViewer({super.key, required this.state, required this.verse});

  @override
  State<TafsirViewer> createState() => _TafsirViewerState();
}

class _TafsirViewerState extends State<TafsirViewer> {
  TafsirTier _tier = TafsirTier.concise;
  String _edition = 'muyassar';

  /// Editions in the current tier that actually have text for this
  /// verse. Every tier has at least one for every verse of this surah
  /// (concise: Muyassar + Jalalayn; medium: Baghawi always present;
  /// long: Qurtubi only), so this is never empty in practice.
  List<TafsirEdition> get _tierEditions => tafsirEditions
      .where((e) =>
          e.tier == _tier &&
          widget.verse.tafsirText(e.id).trim().isNotEmpty)
      .toList();

  void _pickTier(TafsirTier tier) {
    setState(() {
      _tier = tier;
      final available = _tierEditions;
      if (available.isNotEmpty) _edition = available.first.id;
    });
  }

  String _tierKey(TafsirTier tier) {
    switch (tier) {
      case TafsirTier.concise:
        return 'tierConcise';
      case TafsirTier.medium:
        return 'tierMedium';
      case TafsirTier.long:
        return 'tierLong';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final v = widget.verse;
    final available = _tierEditions;
    if (available.isEmpty) return const SizedBox.shrink();
    final effectiveEdition = available.any((e) => e.id == _edition)
        ? _edition
        : available.first.id;
    final displayText = v.tafsirText(effectiveEdition);
    final isMuyassar = effectiveEdition == 'muyassar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tier selector.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: TafsirTier.values.map((tier) {
              final selected = tier == _tier;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: Key('tafsirTier_${tier.name}'),
                  label: Text(s.t(_tierKey(tier)),
                      style: const TextStyle(fontFamily: 'Tajawal')),
                  selected: selected,
                  selectedColor: AppColors.goldLight,
                  onSelected: (_) => _pickTier(tier),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Edition selector within the tier (non-empty editions only).
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: available.map((e) {
              final selected = e.id == effectiveEdition;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: Key('tafsirEdition_${e.id}'),
                  label: Text(s.isArabic ? e.nameAr : e.nameEn,
                      style: const TextStyle(fontFamily: 'Tajawal')),
                  selected: selected,
                  selectedColor: AppColors.green,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                  onSelected: (_) => setState(() => _edition = e.id),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          displayText,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, height: 1.7),
        ),
        if (isMuyassar) ...[
          const SizedBox(height: 10),
          Text(
            s.t('englishRendering'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            v.tafsirEn,
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 14, height: 1.6),
          ),
        ],
        if (!isMuyassar) ...[
          const SizedBox(height: 8),
          Text(
            s.t('arabicOnly'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ],
    );
  }
}
