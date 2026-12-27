import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../content/pack.dart';
import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/ui/components.dart';
import 'explore_data.dart';
import 'explore_strings.dart';

/// What every Explore screen needs: the interface language, packs, voice.
class ExploreKit {
  ExploreKit(this.ref);
  final WidgetRef ref;

  String get ui => effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
  ExploreStrings get s => ExploreStrings.of(ui);
  int get age => ref.read(appProvider).activeChild?.age ?? 5;
  AudioService get audio => ref.read(audioProvider);

  Pack? pack(String lang) => ref.read(packsProvider)[lang];
  List<AbcItem> alphabet(String lang) {
    final p = pack(lang);
    return p == null ? const [] : alphabetOf(p);
  }

  /// Says an instruction in the interface language.
  Future<void> instruct(String text) => audio.say(Utterance(lang: ui, locale: ttsLocaleForUi(ui), text: text));

  /// Says content in a content language ('en' or 'ur').
  Future<void> say(String lang, String text, {String? clipId}) {
    final p = pack(lang);
    final locale = p?.ttsLocale ?? (lang == 'ur' ? 'ur-PK' : 'en-US');
    return audio.say(Utterance(lang: lang, locale: locale, text: text, clipId: clipId));
  }

  Future<void> sayName(String lang, Letter l) => say(lang, l.name, clipId: 'letter-${l.id}-name');
  Future<void> saySound(String lang, Letter l) => say(lang, l.soundSpeak, clipId: 'letter-${l.id}-sound');
  Future<void> sayNumber(String lang, NumberItem n) => say(lang, n.name(lang));

  /// The default content language: the child's active one if Explore has it.
  String defaultLang() {
    final active = ref.read(appProvider).activeChild?.activeLanguage;
    return exploreLanguages.contains(active) ? active! : 'en';
  }

  TextStyle content(String lang, double size, {Color color = HarfColors.ink, FontWeight? weight}) =>
      contentStyle(pack(lang)?.fontFamily ?? 'Andika', size, color: color, weight: weight);

  TextDirection dir(String lang) => lang == 'ur' ? TextDirection.rtl : TextDirection.ltr;
  String font(String lang) => pack(lang)?.fontFamily ?? 'Andika';
}

// ------------------------------------------------------------------ scores

/// Best stars (0-3) per test level, per child, kept on the phone.
class ExploreScores extends Notifier<Map<String, int>> {
  static const prefsKey = 'harf.explore.v1';

  @override
  Map<String, int> build() {
    try {
      final raw = ref.read(progressStoreProvider).prefs.getString(prefsKey);
      if (raw == null) return {};
      return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  String _key(String test, int level) => '${ref.read(appProvider).activeChildId ?? '-'}|$test|$level';

  int best(String test, int level) => state[_key(test, level)] ?? 0;

  void record(String test, int level, int stars) {
    if (stars > 0) {
      try {
        ref.read(appProvider.notifier).rewardExplore();
      } catch (_) {}
    }
    final k = _key(test, level);
    if ((state[k] ?? 0) >= stars) return;
    state = {...state, k: stars};
    try {
      ref.read(progressStoreProvider).prefs.setString(prefsKey, jsonEncode(state));
    } catch (_) {}
  }
}

final exploreScoresProvider = NotifierProvider<ExploreScores, Map<String, int>>(ExploreScores.new);

// ------------------------------------------------------------------ widgets

/// A calm page with a back button and a big title.
class ExploreScaffold extends StatelessWidget {
  const ExploreScaffold({
    super.key,
    required this.title,
    required this.body,
    this.trailing,
    this.color = HarfColors.cream,
  });
  final String title;
  final Widget body;
  final Widget? trailing;
  final Color color;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: color,
    body: PhoolGround(
      color: color,
      child: SafeArea(
        child: Column(
          children: [
            const PhoolBand(height: 28),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  RoundButton(
                    key: const ValueKey('explore-back'),
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                    size: 56,
                    label: 'Back',
                    iconColor: HarfColors.inkSoft,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(context, 26, weight: FontWeight.w700),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    ),
  );
}

/// English / Urdu switch.
class LangToggle extends StatelessWidget {
  const LangToggle({super.key, required this.lang, required this.onChanged});
  final String lang;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (code, label, font) in const [('en', 'ABC', 'Fredoka'), ('ur', 'اب', 'NotoNastaliqUrdu')])
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: HarfChip(
            key: ValueKey('lang-$code'),
            selected: lang == code,
            semanticLabel: code == 'en' ? 'English' : 'اردو',
            onTap: () => onChanged(code),
            child: Text(label, style: contentStyle(font, 18, weight: FontWeight.w700).copyWith(height: 1.3)),
          ),
        ),
    ],
  );
}

/// Three stars, filled up to [stars].
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.size = 22});
  final int stars;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Icon(Icons.star_rounded, size: size, color: i < stars ? HarfColors.sun : HarfColors.locked),
    ],
  );
}

/// A big colourful tile with an emoji or glyph, used for menus.
class ExploreTile extends StatelessWidget {
  const ExploreTile({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    this.emoji,
    this.glyph,
    this.glyphStyle,
    this.footer,
    this.height = 150,
  });
  final String label;
  final VoidCallback onTap;
  final Color color;
  final String? emoji;
  final String? glyph;
  final TextStyle? glyphStyle;
  final Widget? footer;
  final double height;

  @override
  Widget build(BuildContext context) {
    final onDark = color.computeLuminance() < 0.4;
    final fg = onDark ? Colors.white : HarfColors.ink;
    return Chunky(
      onTap: onTap,
      semanticLabel: label,
      color: color,
      lipColor: HarfColors.deep(color, 0.14),
      radius: HarfRadii.card,
      height: height,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (emoji != null)
            Text(
              emoji!,
              style: emojiStyle.copyWith(fontSize: height * 0.3),
              textDirection: TextDirection.ltr,
            ),
          if (glyph != null)
            Flexible(
              child: FittedBox(
                child: Text(
                  glyph!,
                  style: (glyphStyle ?? displayStyle(context, 44, weight: FontWeight.w700)).copyWith(
                    color: onDark ? Colors.white : null,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(context, 18, weight: FontWeight.w700, color: fg),
          ),
          ?footer,
        ],
      ),
    );
  }
}

/// A row of pictures to count: [count] copies of [thing], wrapped.
class CountPictures extends StatelessWidget {
  const CountPictures({super.key, required this.thing, required this.count, this.size = 34, this.highlight = -1});
  final String thing;
  final int count;
  final double size;

  /// Index of the picture currently being counted aloud, or -1.
  final int highlight;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 4,
    runSpacing: 4,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedScale(
          scale: i == highlight ? 1.35 : 1,
          duration: const Duration(milliseconds: 200),
          child: Text(
            thing,
            style: emojiStyle.copyWith(fontSize: size),
            textDirection: TextDirection.ltr,
          ),
        ),
    ],
  );
}

/// Grid of evenly sized children that fits [columns] per row.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children, this.columns = 2, this.padding = const EdgeInsets.all(16)});
  final List<Widget> children;
  final int columns;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: padding,
    child: LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final w = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    ),
  );
}

/// Shakes a child once per change of [trigger]; re-exported for screens.
typedef ExploreShake = Shake;
