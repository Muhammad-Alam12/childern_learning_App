import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../content/pack.dart';
import '../../core/providers.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/time/time_limit.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../learning/review.dart';
import '../../widgets/common.dart';
import '../onboarding/onboarding_screen.dart';

/// The grown-up area (reached through the maths gate).
class ParentScreen extends ConsumerStatefulWidget {
  const ParentScreen({super.key});

  @override
  ConsumerState<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends ConsumerState<ParentScreen> {
  String? _reportChild;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(appProvider);
    final packs = ref.watch(packsProvider);
    final ctl = ref.read(appProvider.notifier);
    final reportChild =
        s.children.where((c) => c.id == (_reportChild ?? s.activeChild?.id)).firstOrNull ?? s.activeChild;
    final usedLangs = {for (final c in s.children) ...c.languages}.where(packs.containsKey).toList();

    Widget section(String title, List<Widget> children, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: t.titleLarge)),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );

    return Theme(
      data: buildAdultTheme(Theme.of(context)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.parentTitle, style: t.titleLarge),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: l.back,
            onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            section(l.children, [
              for (final c in s.children)
                ListTile(
                  key: ValueKey('child-${c.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(backgroundColor: HarfColors.adultBg, child: Pic(c.avatar, size: 24)),
                  title: Text(c.name, style: t.titleMedium),
                  subtitle: Text(
                    '${l.yearsOld(c.age)} · ${c.languages.where(packs.containsKey).map((x) => packs[x]!.nativeName).join(' · ')}',
                    style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft),
                  ),
                  trailing: const Icon(Icons.edit_rounded),
                  onTap: () => showChildEditor(context, ref, child: c),
                ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: ctl.canAddChild ? () => showChildEditor(context, ref) : null,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(ctl.canAddChild ? l.addChild : l.upToFour),
              ),
            ], trailing: Text('${s.children.length}/${AppState.maxChildren}', style: t.bodyMedium)),
            section(l.dailyLimit, [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in TimeLimit.options)
                    ChoiceChip(
                      label: Text(m == 0 ? l.limitOff : l.minutesShort(m)),
                      selected: s.settings.dailyLimitMinutes == m,
                      onSelected: (_) => ctl.setDailyLimit(m),
                    ),
                ],
              ),
            ]),
            if (reportChild != null)
              section(l.progressReport, [
                if (s.children.length > 1)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in s.children)
                        ChoiceChip(
                          label: Text(c.name),
                          selected: c.id == reportChild.id,
                          onSelected: (_) => setState(() => _reportChild = c.id),
                        ),
                    ],
                  ),
                ProgressReport(child: reportChild),
              ]),
            section(l.voices, [for (final code in usedLangs) VoiceStatusTile(pack: packs[code]!)]),
            section(l.aboutHarf, [
              Text(l.appLanguage, style: t.titleMedium),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final code in supportedUiLanguages)
                    ChoiceChip(
                      label: Text(
                        const {'en': 'English', 'ur': 'اردو', 'ar': 'العربية'}[code]!,
                        style: TextStyle(fontFamily: uiFontFor(code), height: lineHeightFor(uiFontFor(code))),
                      ),
                      selected: effectiveUiLocale(s.settings.uiLocale) == code,
                      onSelected: (_) => ctl.setUiLocale(code),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.soundEffects),
                value: s.settings.soundOn,
                onChanged: ctl.setSound,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.vibration),
                value: s.settings.hapticsOn,
                onChanged: ctl.setHaptics,
              ),
              SwitchListTile(
                key: const ValueKey('calm-motion'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.calmMotion),
                subtitle: Text(l.calmMotionHint, style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft)),
                value: s.settings.calmMotion,
                onChanged: ctl.setCalmMotion,
              ),
              ListTile(
                key: const ValueKey('show-intro'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.replay_rounded),
                title: Text(l.showIntro),
                onTap: () {
                  ctl.setOnboardingDone(false);
                  context.go('/onboarding');
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(l.licences),
                onTap: () => showLicensePage(context: context, applicationName: 'Harf', applicationVersion: '1.1.0'),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined, color: HarfColors.leafDeep),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.privacyNote, style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft)),
                  ),
                ],
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class ProgressReport extends ConsumerWidget {
  const ProgressReport({super.key, required this.child});
  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final packs = ref.watch(packsProvider);
    final s = ref.watch(appProvider);
    final now = ref.watch(clockProvider)();
    final week = s.minutesLastDays(child.id, now, 7);
    final today = week.last;
    final weekTotal = week.fold<int>(0, (a, b) => a + b);
    final maxDay = week.fold<int>(1, (a, b) => b > a ? b : a);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(l.minutesToday(today), style: t.titleMedium),
        Text(l.minutesWeek(weekTotal), style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft)),
        const SizedBox(height: 8),
        SizedBox(
          height: 54,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final m in week)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 6 + 48 * (m / maxDay),
                    decoration: BoxDecoration(
                      color: HarfColors.adultAccent.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final code in child.languages.where(packs.containsKey)) ...[
          const Divider(height: 28),
          _LangReport(pack: packs[code]!, child: child),
        ],
      ],
    );
  }
}

class _LangReport extends ConsumerWidget {
  const _LangReport({required this.pack, required this.child});
  final Pack pack;
  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = child.progressFor(pack.id);
    final learned = pack.letters.where((x) => SpacedReview.isLearned(p.letters[x.id])).length;
    final practise = SpacedReview.needsPractice(p.letters);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(pack.nativeName, style: contentStyle(pack.fontFamily, 20, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(l.lettersLearned(learned, pack.letters.length), style: t.bodyLarge),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pack.letters.isEmpty ? 0 : learned / pack.letters.length,
            minHeight: 12,
            backgroundColor: HarfColors.adultBg,
            valueColor: const AlwaysStoppedAnimation(HarfColors.leaf),
          ),
        ),
        const SizedBox(height: 6),
        Text(l.lessonsDone(p.lessonsCompleted), style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft)),
        const SizedBox(height: 8),
        Text(l.practiseNext, style: t.titleMedium),
        const SizedBox(height: 4),
        if (practise.isEmpty)
          Text(l.nothingToPractise, style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in practise)
                if (pack.letterOrNull(id) != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFE9EEF3), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      pack.letter(id).glyph,
                      textDirection: pack.direction,
                      style: contentStyle(pack.fontFamily, 26, weight: FontWeight.w700),
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}

/// Shows whether the phone has a text-to-speech voice for a pack's language.
class VoiceStatusTile extends ConsumerWidget {
  const VoiceStatusTile({super.key, required this.pack});
  final Pack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ok = ref.watch(voiceAvailableProvider(pack.ttsLocale));
    final available = ok.asData?.value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        available == false ? Icons.volume_off_rounded : Icons.record_voice_over_rounded,
        color: available == false ? HarfColors.coralDark : HarfColors.leafDeep,
      ),
      title: Text(available == false ? l.voiceMissing(pack.nativeName) : l.voiceReady(pack.nativeName)),
    );
  }
}

/// Add or edit a child profile.
Future<void> showChildEditor(BuildContext context, WidgetRef ref, {ChildProfile? child}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: HarfColors.adultBg,
  builder: (_) => Theme(
    data: buildAdultTheme(Theme.of(context)),
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ChildEditor(child: child),
    ),
  ),
);

class ChildEditor extends ConsumerStatefulWidget {
  const ChildEditor({super.key, this.child});
  final ChildProfile? child;

  @override
  ConsumerState<ChildEditor> createState() => _ChildEditorState();
}

class _ChildEditorState extends ConsumerState<ChildEditor> {
  late final _name = TextEditingController(text: widget.child?.name ?? '');
  late int _age = widget.child?.age ?? 5;
  late String _avatar = widget.child?.avatar ?? avatarChoices[1];
  late final Set<String> _langs = {...?widget.child?.languages};
  bool _someLetters = false;

  @override
  void initState() {
    super.initState();
    if (_langs.isEmpty) {
      final packs = ref.read(packsProvider);
      if (packs.isNotEmpty) _langs.add(packs.keys.first);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final ctl = ref.read(appProvider.notifier);
    final packs = ref.read(packsProvider);
    final langs = packs.keys.where(_langs.contains).toList();
    if (_name.text.trim().isEmpty || langs.isEmpty) return;
    String? id = widget.child?.id;
    if (id == null) {
      id = ctl.addChild(name: _name.text, age: _age, languages: langs, avatar: _avatar)?.id;
    } else {
      ctl.updateChild(id, name: _name.text, age: _age, languages: langs, avatar: _avatar);
    }
    if (id != null && _someLetters) {
      for (final lang in langs) {
        ctl.skipUnits(id, lang, 2);
      }
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final c = widget.child!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.deleteChildConfirm(c.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
        ],
      ),
    );
    if (ok == true && mounted) {
      ref.read(appProvider.notifier).removeChild(c.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final packs = ref.watch(packsProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.child == null ? l.addChild : l.editChild, style: t.titleLarge),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('child-name'),
              controller: _name,
              maxLength: 20,
              decoration: InputDecoration(labelText: l.childName, counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Text(l.childAge, style: t.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (var a = 3; a <= 7; a++)
                  ChoiceChip(label: Text('$a'), selected: _age == a, onSelected: (_) => setState(() => _age = a)),
              ],
            ),
            const SizedBox(height: 12),
            AvatarPicker(selected: _avatar, onPick: (a) => setState(() => _avatar = a)),
            const SizedBox(height: 12),
            Text(l.languages, style: t.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final p in packs.values)
                  FilterChip(
                    label: Text(p.nativeName, style: contentStyle(p.fontFamily, 16).copyWith(height: 1.3)),
                    selected: _langs.contains(p.id),
                    onSelected: (v) => setState(() => v ? _langs.add(p.id) : _langs.remove(p.id)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.startingPoint, style: t.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l.startBeginner),
                  selected: !_someLetters,
                  onSelected: (_) => setState(() => _someLetters = false),
                ),
                ChoiceChip(
                  label: Text(l.startSomeLetters),
                  selected: _someLetters,
                  onSelected: (_) => setState(() => _someLetters = true),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const ValueKey('child-save'),
              onPressed: _name.text.trim().isEmpty || _langs.isEmpty ? null : _save,
              child: Text(l.save),
            ),
            if (widget.child != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded, color: HarfColors.coralDark),
                label: Text(l.delete, style: const TextStyle(color: HarfColors.coralDark)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
