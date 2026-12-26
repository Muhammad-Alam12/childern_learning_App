import 'package:flutter/material.dart';

import '../../core/gate/parent_gate.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/ui/components.dart';

/// Shows the grown-up check. Completes with true when answered correctly.
Future<bool> showParentGate(BuildContext context, {ParentGate? gate}) async {
  final ok = await showHarfDialog<bool>(context, (_) => ParentGateDialog(gate: gate ?? ParentGate()));
  return ok ?? false;
}

class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({super.key, required this.gate});
  final ParentGate gate;

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  String _input = '';
  bool _wrong = false;

  void _press(String k) {
    setState(() {
      _wrong = false;
      if (k == '<') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (_input.length < 3) {
        _input += k;
      }
    });
  }

  void _submit() {
    if (widget.gate.submit(_input)) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _wrong = true;
        _input = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final q = widget.gate.question;
    Widget key(String k, {IconData? icon}) => Padding(
      padding: const EdgeInsets.all(5),
      child: SizedBox(
        width: 64,
        height: 56,
        child: FilledButton.tonal(
          key: ValueKey('gate-key-$k'),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: () => _press(k),
          child: icon != null
              ? Icon(icon)
              : Text(
                  k,
                  style: const TextStyle(fontFamily: 'Andika', fontSize: 24, fontWeight: FontWeight.w700),
                ),
        ),
      ),
    );
    return Dialog(
      backgroundColor: HarfColors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HarfRadii.bigCard)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Critter(kind: CritterKind.owl, pose: CritterPose.thinking, size: 84, semanticLabel: null),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded, color: HarfColors.adultAccent, size: 22),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(l.forGrownUps, style: t.titleLarge, maxLines: 2, textAlign: TextAlign.center),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l.gateHint,
                style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${q.a} + ${q.b} = ${_input.isEmpty ? '?' : _input}',
                  key: const ValueKey('gate-question'),
                  style: const TextStyle(
                    fontFamily: 'Andika',
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: HarfColors.ink,
                  ),
                ),
              ),
              SizedBox(
                height: 28,
                child: _wrong ? Text(l.gateWrong, style: t.bodyMedium?.copyWith(color: HarfColors.coralDark)) : null,
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [key('1'), key('2'), key('3')]),
                    Row(mainAxisSize: MainAxisSize.min, children: [key('4'), key('5'), key('6')]),
                    Row(mainAxisSize: MainAxisSize.min, children: [key('7'), key('8'), key('9')]),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        key('<', icon: Icons.backspace_rounded),
                        key('0'),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: SizedBox(
                            width: 64,
                            height: 56,
                            child: FilledButton(
                              key: const ValueKey('gate-ok'),
                              style: FilledButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              onPressed: _input.isEmpty ? null : _submit,
                              child: const Icon(Icons.check_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
            ],
          ),
        ),
      ),
    );
  }
}
