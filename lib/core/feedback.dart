import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio/audio_service.dart';
import 'providers.dart';

/// Sound + haptic feedback in one call, honouring the grown-up's settings.
class Fx {
  static void _haptic(WidgetRef ref, Future<void> Function() h) {
    if (ref.read(appProvider).settings.hapticsOn) h();
  }

  static void tap(WidgetRef ref) {
    ref.read(audioProvider).sfx(Sfx.tap);
    _haptic(ref, HapticFeedback.selectionClick);
  }

  static void correct(WidgetRef ref) {
    ref.read(audioProvider).sfx(Sfx.correct);
    _haptic(ref, HapticFeedback.lightImpact);
  }

  static void tryAgain(WidgetRef ref) {
    ref.read(audioProvider).sfx(Sfx.tryAgain);
    _haptic(ref, HapticFeedback.selectionClick);
  }

  static void success(WidgetRef ref) {
    ref.read(audioProvider).sfx(Sfx.success);
    _haptic(ref, HapticFeedback.mediumImpact);
  }

  static void play(WidgetRef ref, Sfx s) => ref.read(audioProvider).sfx(s);
}
