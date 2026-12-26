import 'package:flutter/material.dart';

import '../../../widgets/common.dart';

class ChoiceOption {
  const ChoiceOption({required this.id, required this.child, this.label});
  final String id;
  final Widget child;
  final String? label;
}

/// A prompt on top and big answer cards below. Wrong cards shake and fade;
/// the child keeps trying until the right one, with no penalty shown.
class ChoiceBoard extends StatefulWidget {
  const ChoiceBoard({
    super.key,
    required this.prompt,
    required this.options,
    required this.answerId,
    required this.onAttempt,
    required this.onSolved,
    this.onWrongPicked,
    this.cardSize = 140,
    this.cardHeight,
  });

  final Widget prompt;
  final List<ChoiceOption> options;
  final String answerId;
  final void Function(bool correct) onAttempt;
  final VoidCallback onSolved;
  final ValueChanged<String>? onWrongPicked;
  final double cardSize;
  final double? cardHeight;

  @override
  State<ChoiceBoard> createState() => _ChoiceBoardState();
}

class _ChoiceBoardState extends State<ChoiceBoard> {
  final Set<String> _wrong = {};
  final Map<String, int> _shake = {};
  bool _solved = false;

  void _pick(String id) {
    if (_solved || _wrong.contains(id)) return;
    final ok = id == widget.answerId;
    widget.onAttempt(ok);
    setState(() {
      if (ok) {
        _solved = true;
      } else {
        _wrong.add(id);
        _shake[id] = (_shake[id] ?? 0) + 1;
      }
    });
    if (ok) {
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (mounted) widget.onSolved();
      });
    } else {
      widget.onWrongPicked?.call(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.options.length;
    final size = n >= 4 ? widget.cardSize * 0.92 : widget.cardSize;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = n == 4 || box.maxWidth < size * n + 16 * (n - 1) ? 2 : n;
        final w = cols == 2 ? ((box.maxWidth - 56) / 2).clamp(100.0, size * 1.25) : size;
        return Column(
          children: [
            Expanded(flex: 5, child: Center(child: widget.prompt)),
            Expanded(
              flex: 6,
              child: Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final o in widget.options)
                      AnswerCard(
                        key: ValueKey('option-${o.id}'),
                        width: w,
                        height: widget.cardHeight ?? w,
                        shake: _shake[o.id] ?? 0,
                        semanticLabel: o.label,
                        state: _solved && o.id == widget.answerId
                            ? AnswerState.correct
                            : (_wrong.contains(o.id) ? AnswerState.wrong : AnswerState.idle),
                        onTap: () => _pick(o.id),
                        child: o.child,
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
