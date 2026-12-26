import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'content/pack_repository.dart';
import 'core/audio/audio_service.dart';
import 'core/providers.dart';
import 'core/storage/progress_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait only: no rotation glitches mid-lesson.
  unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));

  final prefs = await SharedPreferences.getInstance();
  final store = ProgressStore(prefs);
  final state = store.load();
  // Packs are bundled and small, so they load before the first frame and every
  // screen opens instantly afterwards.
  final packs = await PackRepository(rootBundle).loadAll();
  final audio = DeviceAudioService()..sfxEnabled = state.settings.soundOn;
  unawaited(audio.init());

  LicenseRegistry.addLicense(() async* {
    for (final f in ['Andika', 'Fredoka', 'NotoNaskhArabic', 'NotoNastaliqUrdu']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$f.txt');
      yield LicenseEntryWithLineBreaks([f], text);
    }
  });

  runApp(
    ProviderScope(
      overrides: [
        progressStoreProvider.overrideWithValue(store),
        initialStateProvider.overrideWithValue(state),
        packsProvider.overrideWithValue(packs),
        audioProvider.overrideWithValue(audio),
      ],
      child: const HarfApp(),
    ),
  );
}
