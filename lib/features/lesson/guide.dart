import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/ui/components.dart';

/// What the guide (Faza the fox) is saying and how it looks right now.
@immutable
class GuideLine {
  const GuideLine({this.text, this.pose = CritterPose.idle});
  final String? text;
  final CritterPose pose;
}

/// Drives the lesson guide: every spoken instruction also appears in the
/// guide's speech bubble, and the guide reacts to answers.
class GuideController extends ValueNotifier<GuideLine> {
  GuideController() : super(const GuideLine());
  Timer? _timer;
  bool _disposed = false;

  /// Activities speak from initState, i.e. during a build: apply the change
  /// right after that frame instead of rebuilding mid-build.
  void _set(GuideLine line) {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) value = line;
      });
    } else {
      value = line;
    }
  }

  void _then(Duration d, CritterPose pose) {
    _timer?.cancel();
    _timer = Timer(d, () => _set(GuideLine(text: value.text, pose: pose)));
  }

  /// Show [text] in the bubble while the voice says it.
  void say(String text) {
    _set(GuideLine(text: text, pose: CritterPose.talk));
    final ms = (text.length * 75).clamp(1200, 4000);
    _then(Duration(milliseconds: ms), CritterPose.idle);
  }

  /// React to an answer: a cheer when right, a thoughtful look when not.
  void react(bool correct) {
    _set(GuideLine(text: value.text, pose: correct ? CritterPose.cheer : CritterPose.thinking));
    _then(const Duration(milliseconds: 1500), CritterPose.idle);
  }

  void pose(CritterPose p) {
    _timer?.cancel();
    _set(GuideLine(text: value.text, pose: p));
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// The fox with a speech bubble that shows the current voice prompt.
class GuideBar extends StatelessWidget {
  const GuideBar({super.key, required this.controller, this.height = 84});
  final GuideController controller;
  final double height;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<GuideLine>(
    valueListenable: controller,
    builder: (context, line, _) => SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Critter(key: const ValueKey('guide-fox'), kind: CritterKind.fox, pose: line.pose, size: height),
          const SizedBox(width: 4),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedSwitcher(
                duration: HarfMotion.of(context, HarfMotion.base),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    alignment: AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
                    scale: Tween(begin: 0.85, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: line.text == null || line.text!.isEmpty
                    ? const SizedBox.shrink()
                    : SpeechBubble(
                        key: ValueKey(line.text),
                        text: line.text!,
                        maxLines: 2,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17, color: HarfColors.ink),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
