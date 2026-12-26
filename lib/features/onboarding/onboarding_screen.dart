import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../content/pack.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/harf_logo.dart';
import '../../widgets/ui/components.dart';

const avatarChoices = ['🦊', '🐼', '🦁', '🐰', '🐢', '🦉', '🐬', '🦄'];

/// First launch: who it is for, pick languages, child name and age, ready.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});
  final int initialPage;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pc = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  final Set<String> _langs = {};
  final _name = TextEditingController();
  int _age = 5;
  String _avatar = avatarChoices.first;

  static const pages = 4;

  @override
  void initState() {
    super.initState();
    final packs = ref.read(packsProvider);
    final ui = effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
    if (packs.containsKey(ui)) _langs.add(ui);
    if (_langs.isEmpty && packs.isNotEmpty) _langs.add(packs.keys.first);
  }

  @override
  void dispose() {
    _pc.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _hasChildren => ref.read(appProvider).children.isNotEmpty;

  bool get _canContinue => switch (_page) {
    1 => _langs.isNotEmpty,
    2 => _name.text.trim().isNotEmpty || _hasChildren,
    _ => true,
  };

  void _go(int page) {
    FocusScope.of(context).unfocus();
    _pc.animateToPage(page, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  void _finish() {
    final ctl = ref.read(appProvider.notifier);
    final packs = ref.read(packsProvider);
    final langs = packs.keys.where(_langs.contains).toList();
    if (_name.text.trim().isNotEmpty && ctl.canAddChild) {
      ctl.addChild(name: _name.text, age: _age, languages: langs, avatar: _avatar);
    }
    ctl.setOnboardingDone(true);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const [HarfColors.peach, HarfColors.skyLight, HarfColors.mint, HarfColors.butter][_page],
              HarfColors.cream,
            ],
            stops: const [0, 0.55],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pc,
                  onPageChanged: (p) => setState(() => _page = p),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_welcome(l), _languages(l), _child(l), _ready(l)],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Row(
                  children: [
                    if (_page > 0)
                      RoundButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => _go(_page - 1),
                        size: 56,
                        label: l.back,
                        iconColor: HarfColors.inkSoft,
                      )
                    else
                      const SizedBox(width: 56),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < pages; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: i == _page ? 26 : 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: i == _page ? HarfColors.coral : HarfColors.lockedDeep,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    HarfButton(
                      key: const ValueKey('onboarding-next'),
                      label: _page == pages - 1 ? l.start : l.next,
                      kind: _page == pages - 1 ? HarfButtonKind.go : HarfButtonKind.primary,
                      onTap: _canContinue ? (_page == pages - 1 ? _finish : () => _go(_page + 1)) : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scroll(List<Widget> children) =>
      ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 12), children: children);

  Widget _welcome(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final current = effectiveUiLocale(ref.watch(appProvider).settings.uiLocale);
    const names = {'en': 'English', 'ur': 'اردو', 'ar': 'العربية'};
    return _scroll([
      const SizedBox(height: 4),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Critter(kind: CritterKind.fox, pose: CritterPose.happy, size: 112),
          SizedBox(width: 4),
          HarfLogo(size: 116),
          SizedBox(width: 4),
          Critter(kind: CritterKind.owl, pose: CritterPose.idle, size: 92),
        ],
      ),
      const SizedBox(height: 20),
      Text(l.onboardWhoTitle, style: t.headlineMedium, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Text(
        l.onboardWhoBody,
        style: t.bodyLarge?.copyWith(color: HarfColors.inkSoft),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 28),
      Text(l.appLanguage, style: t.titleMedium, textAlign: TextAlign.center),
      const SizedBox(height: 10),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final code in supportedUiLanguages)
            HarfChip(
              selected: current == code,
              semanticLabel: names[code],
              onTap: () {
                ref.read(appProvider.notifier).setUiLocale(code);
                final packs = ref.read(packsProvider);
                if (packs.containsKey(code)) setState(() => _langs.add(code));
              },
              child: Text(
                names[code]!,
                style: TextStyle(
                  fontFamily: uiFontFor(code),
                  fontSize: 18,
                  height: lineHeightFor(uiFontFor(code)),
                  color: HarfColors.ink,
                ),
              ),
            ),
        ],
      ),
    ]);
  }

  Widget _languages(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final packs = ref.watch(packsProvider).values.toList();
    return _scroll([
      const Center(
        child: Critter(kind: CritterKind.owl, pose: CritterPose.thinking, size: 96),
      ),
      const SizedBox(height: 6),
      Text(l.onboardLanguagesTitle, style: t.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(
        l.onboardLanguagesBody,
        style: t.bodyLarge?.copyWith(color: HarfColors.inkSoft),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 20),
      for (final p in packs) ...[
        LanguageCard(
          pack: p,
          selected: _langs.contains(p.id),
          onTap: () => setState(() => _langs.contains(p.id) ? _langs.remove(p.id) : _langs.add(p.id)),
        ),
        const SizedBox(height: 14),
      ],
    ]);
  }

  Widget _child(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    return _scroll([
      const Center(
        child: Critter(kind: CritterKind.turtle, pose: CritterPose.happy, size: 96),
      ),
      const SizedBox(height: 6),
      Text(l.onboardChildTitle, style: t.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 20),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        maxLength: 20,
        style: t.titleLarge,
        decoration: InputDecoration(labelText: l.childName, counterText: ''),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 20),
      Text(l.childAge, style: t.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var a = 3; a <= 7; a++)
            HarfChip(
              selected: _age == a,
              onTap: () => setState(() => _age = a),
              child: Text(
                '$a',
                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                  color: HarfColors.ink,
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 20),
      Text(l.chooseAvatar, style: t.titleMedium),
      const SizedBox(height: 8),
      AvatarPicker(selected: _avatar, onPick: (a) => setState(() => _avatar = a)),
    ]);
  }

  Widget _ready(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final name = _name.text.trim();
    Widget promise(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: HarfColors.leafLight, shape: BoxShape.circle),
            child: Icon(icon, color: HarfColors.leafDeep),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: t.bodyLarge)),
        ],
      ),
    );
    return _scroll([
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Critter(kind: CritterKind.cat, pose: CritterPose.cheer, size: 82),
          Container(
            width: 104,
            height: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: HarfColors.sun, width: 5),
              boxShadow: HarfShadows.lip(HarfColors.sunDeep, 5),
            ),
            child: PopIn(child: Pic(_avatar, size: 60)),
          ),
          const Critter(kind: CritterKind.fox, pose: CritterPose.cheer, size: 82),
        ],
      ),
      const SizedBox(height: 12),
      Text(l.onboardReadyTitle, style: t.headlineMedium, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      if (name.isNotEmpty)
        Text(
          l.onboardReadyBody(name),
          style: t.bodyLarge?.copyWith(color: HarfColors.inkSoft),
          textAlign: TextAlign.center,
        ),
      const SizedBox(height: 20),
      HarfCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            promise(Icons.block_rounded, l.promiseNoAds),
            promise(Icons.wifi_off_rounded, l.promiseOffline),
            promise(Icons.save_rounded, l.promiseProgress),
            promise(Icons.spa_rounded, l.promiseCalm),
          ],
        ),
      ),
    ]);
  }
}

class LanguageCard extends StatelessWidget {
  const LanguageCard({super.key, required this.pack, required this.selected, required this.onTap});
  final Pack pack;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sample = pack.letters.take(3).map((l) => l.glyph).join(pack.isRtl ? ' ' : ' ');
    return Semantics(
      selected: selected,
      child: Chunky(
        onTap: onTap,
        semanticLabel: pack.name,
        color: selected ? const Color(0xFFFFEDE3) : Colors.white,
        lipColor: selected ? HarfColors.coral : HarfColors.line,
        border: BorderSide(color: selected ? HarfColors.coral : HarfColors.line, width: 3),
        radius: 26,
        depth: 6,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: HarfColors.cream, borderRadius: BorderRadius.circular(18)),
              child: Text(
                sample,
                textDirection: pack.direction,
                style: contentStyle(pack.fontFamily, 22).copyWith(height: 1.2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pack.nativeName,
                    style: contentStyle(pack.fontFamily, 22, weight: FontWeight.w700).copyWith(height: 1.4),
                  ),
                  if (pack.nativeName != pack.name)
                    Text(pack.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HarfColors.inkSoft)),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: selected
                  ? const Icon(Icons.check_circle_rounded, color: HarfColors.coral, size: 34, key: ValueKey(1))
                  : const Icon(Icons.circle_outlined, color: HarfColors.lockedDeep, size: 34, key: ValueKey(0)),
            ),
          ],
        ),
      ),
    );
  }
}

class AvatarPicker extends StatelessWidget {
  const AvatarPicker({super.key, required this.selected, required this.onPick});
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final a in avatarChoices)
        Semantics(
          selected: a == selected,
          child: Chunky(
            onTap: () => onPick(a),
            semanticLabel: a,
            shape: const CircleBorder(),
            color: a == selected ? HarfColors.peach : Colors.white,
            lipColor: a == selected ? HarfColors.coral : HarfColors.line,
            border: BorderSide(color: a == selected ? HarfColors.coral : HarfColors.line, width: 3),
            depth: 4,
            width: 64,
            height: 64,
            child: Pic(a, size: 34),
          ),
        ),
    ],
  );
}
