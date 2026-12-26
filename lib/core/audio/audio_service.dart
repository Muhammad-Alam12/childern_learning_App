import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../content/pack.dart';

enum Sfx { tap, correct, tryAgain, success, sticker, page, grow }

/// Something to say: a recorded clip if one is bundled, otherwise speech.
class Utterance {
  const Utterance({required this.lang, required this.locale, required this.text, this.clipId});

  /// Pack id, e.g. 'ur'. Recorded clips live in `assets/packs/<lang>/audio/`.
  final String lang;

  /// Text-to-speech locale, e.g. 'ur-PK'.
  final String locale;
  final String text;

  /// e.g. 'letter-be-name'. A file `assets/packs/<lang>/audio/<clipId>.mp3`
  /// overrides text-to-speech automatically.
  final String? clipId;

  String? get clipAsset => clipId == null ? null : 'assets/packs/$lang/audio/$clipId.mp3';
}

/// Plays voices and sound effects. Never throws: a missing voice or a failed
/// player just means silence, and the text is always on screen as well.
abstract class AudioService {
  Future<void> init();

  /// Speaks and completes when finished. [onWord] gets the index of the word
  /// being spoken (for read-along highlighting).
  Future<void> say(Utterance u, {void Function(int wordIndex)? onWord});

  Future<void> sfx(Sfx s);
  Future<void> stop();

  /// Whether a text-to-speech voice exists for [locale] on this device.
  Future<bool> hasVoice(String locale);
  bool hasClip(String asset);

  bool get sfxEnabled;
  set sfxEnabled(bool v);
}

/// Estimated seconds a child-paced voice takes for a word, used for
/// highlighting when the engine gives no word timings.
double estimateWordSeconds(String word) => 0.28 + 0.07 * word.runes.length;

class DeviceAudioService implements AudioService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _voice = AudioPlayer(playerId: 'voice');
  final List<AudioPlayer> _sfxPlayers = List.generate(3, (i) => AudioPlayer(playerId: 'sfx$i'));
  int _nextSfx = 0;
  Set<String> _assets = {};
  final Map<String, bool> _voiceCache = {};
  String? _currentLocale;
  int _speakToken = 0;
  bool _ready = false;

  @override
  bool sfxEnabled = true;

  @override
  Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _assets = manifest.listAssets().toSet();
    } catch (e) {
      debugPrint('Harf audio: no asset manifest ($e)');
    }
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
      for (final p in [..._sfxPlayers]) {
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setPlayerMode(PlayerMode.lowLatency);
      }
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (e) {
      debugPrint('Harf audio init: $e');
    }
    _ready = true;
  }

  @override
  bool hasClip(String asset) => _assets.contains(asset);

  @override
  Future<bool> hasVoice(String locale) async {
    if (_voiceCache.containsKey(locale)) return _voiceCache[locale]!;
    var ok = false;
    try {
      final r = await _tts.isLanguageAvailable(locale);
      ok = r == true || r == 1;
    } catch (_) {
      ok = false;
    }
    _voiceCache[locale] = ok;
    return ok;
  }

  @override
  Future<void> say(Utterance u, {void Function(int wordIndex)? onWord}) async {
    if (!_ready) await init();
    final token = ++_speakToken;
    final words = tokenize(u.text);
    final clip = u.clipAsset;
    try {
      await _tts.stop();
      await _voice.stop();
      if (clip != null && hasClip(clip)) {
        final done = _voice.onPlayerComplete.first;
        await _voice.play(AssetSource(clip.substring('assets/'.length)));
        final timer = onWord == null ? null : _estimateHighlights(words, token, onWord);
        await done.timeout(const Duration(seconds: 30), onTimeout: () {});
        timer?.cancel();
        return;
      }
      if (await hasVoice(u.locale)) {
        if (_currentLocale != u.locale) {
          await _tts.setLanguage(u.locale);
          _currentLocale = u.locale;
        }
        Timer? fallback;
        var gotProgress = false;
        if (onWord != null) {
          final starts = <int>[];
          var pos = 0;
          for (final w in words) {
            final i = u.text.indexOf(w, pos);
            starts.add(i < 0 ? pos : i);
            pos = (i < 0 ? pos : i) + w.length;
          }
          _tts.setProgressHandler((text, start, end, word) {
            if (token != _speakToken) return;
            gotProgress = true;
            fallback?.cancel();
            var idx = 0;
            for (var k = 0; k < starts.length; k++) {
              if (starts[k] <= start) idx = k;
            }
            onWord(idx);
          });
          fallback = Timer(const Duration(milliseconds: 700), () {
            if (!gotProgress && token == _speakToken) fallback = _estimateHighlights(words, token, onWord);
          });
        }
        await _tts.speak(u.text);
        fallback?.cancel();
        return;
      }
    } catch (e) {
      debugPrint('Harf audio say: $e');
    }
    // No voice: still pace the highlight so read-along works silently.
    if (onWord != null) {
      for (var i = 0; i < words.length; i++) {
        if (token != _speakToken) return;
        onWord(i);
        await Future<void>.delayed(Duration(milliseconds: (estimateWordSeconds(words[i]) * 1000).round()));
      }
    }
  }

  Timer? _estimateHighlights(List<String> words, int token, void Function(int) onWord) {
    if (words.isEmpty) return null;
    var i = 0;
    onWord(0);
    Timer? t;
    void schedule() {
      t = Timer(Duration(milliseconds: (estimateWordSeconds(words[i]) * 1000).round()), () {
        if (token != _speakToken) return;
        i++;
        if (i < words.length) {
          onWord(i);
          schedule();
        }
      });
    }

    schedule();
    return t;
  }

  @override
  Future<void> sfx(Sfx s) async {
    if (!sfxEnabled) return;
    final file = switch (s) {
      Sfx.tap => 'tap',
      Sfx.correct => 'correct',
      Sfx.tryAgain => 'try_again',
      Sfx.success => 'success',
      Sfx.sticker => 'sticker',
      Sfx.page => 'page',
      Sfx.grow => 'grow',
    };
    try {
      final p = _sfxPlayers[_nextSfx];
      _nextSfx = (_nextSfx + 1) % _sfxPlayers.length;
      await p.stop();
      await p.play(AssetSource('sfx/$file.wav'), volume: 0.7);
    } catch (e) {
      debugPrint('Harf sfx: $e');
    }
  }

  @override
  Future<void> stop() async {
    _speakToken++;
    try {
      await _tts.stop();
      await _voice.stop();
    } catch (_) {}
  }
}

/// Silent stand-in for tests and screenshots. Records what was said.
class SilentAudioService implements AudioService {
  final List<String> said = [];
  final List<Sfx> effects = [];
  Set<String> clips = {};
  Map<String, bool> voices = {'en-US': true, 'ur-PK': true, 'ar-SA': true};

  @override
  bool sfxEnabled = true;

  @override
  Future<void> init() async {}

  @override
  Future<void> say(Utterance u, {void Function(int wordIndex)? onWord}) async {
    said.add(u.text);
    if (onWord != null) {
      final n = tokenize(u.text).length;
      for (var i = 0; i < n; i++) {
        onWord(i);
      }
    }
  }

  @override
  Future<void> sfx(Sfx s) async {
    if (sfxEnabled) effects.add(s);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<bool> hasVoice(String locale) async => voices[locale] ?? false;

  @override
  bool hasClip(String asset) => clips.contains(asset);
}
