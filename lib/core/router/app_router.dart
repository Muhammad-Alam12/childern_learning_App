import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/explore/explore_screens.dart';
import '../../features/explore/words_screens.dart';
import '../../features/explore/deen_screens.dart';
import '../../features/home/home_screen.dart';
import '../../features/lesson/lesson_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/parent/parent_screen.dart';
import '../../features/rewards/garden_screen.dart';
import '../../features/rewards/sticker_book_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/time_up/time_up_screen.dart';
import '../providers.dart';

/// Routes a child can be on; the daily time limit applies to these.
const childRoutes = ['/home', '/lesson', '/stickers', '/garden', '/explore'];

/// The location on top, including pages opened with push.
String currentPath(GoRouter r) {
  final c = r.routerDelegate.currentConfiguration;
  return c.isEmpty ? '' : c.last.matchedLocation;
}

bool isChildRoute(String path) => childRoutes.any((r) => path == r || path.startsWith('$r/'));

CustomTransitionPage<void> _page(GoRouterState s, Widget child) => CustomTransitionPage(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (context, a, _, child) => MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? child
      : FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, st) {
      final s = ref.read(appProvider);
      final loc = st.matchedLocation;
      if (loc == '/splash') return null;
      final needsSetup = !s.settings.onboardingDone || s.children.isEmpty;
      if (needsSetup && loc != '/onboarding' && loc != '/parent') return '/onboarding';
      final over = ref.read(timeLimitProvider).isOver;
      if (over && isChildRoute(loc)) return '/time-up';
      if (!over && loc == '/time-up') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', pageBuilder: (c, s) => _page(s, const SplashScreen())),
      GoRoute(path: '/onboarding', pageBuilder: (c, s) => _page(s, const OnboardingScreen())),
      GoRoute(path: '/home', pageBuilder: (c, s) => _page(s, const HomeScreen())),
      GoRoute(
        path: '/lesson/:lang/:node',
        pageBuilder: (c, s) =>
            _page(s, LessonScreen(lang: s.pathParameters['lang']!, nodeId: s.pathParameters['node']!)),
      ),
      GoRoute(path: '/stickers', pageBuilder: (c, s) => _page(s, const StickerBookScreen())),
      GoRoute(path: '/garden', pageBuilder: (c, s) => _page(s, const GardenScreen())),
      // The ABC and 123 corner (lib/features/explore).
      GoRoute(path: '/explore', pageBuilder: (c, s) => _page(s, const ExploreHubScreen())),
      GoRoute(
        path: '/explore/abc/:lang',
        pageBuilder: (c, s) => _page(s, AlphabetScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(
        path: '/explore/letter/:lang/:i',
        pageBuilder: (c, s) =>
            _page(s, LetterScreen(lang: s.pathParameters['lang']!, index: int.tryParse(s.pathParameters['i']!) ?? 0)),
      ),
      GoRoute(
        path: '/explore/trace/:set/:i',
        pageBuilder: (c, s) => _page(
          s,
          TraceSeriesScreen(set: s.pathParameters['set']!, index: int.tryParse(s.pathParameters['i']!) ?? 0),
        ),
      ),
      GoRoute(
        path: '/explore/games/:lang',
        pageBuilder: (c, s) => _page(s, GamesScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(
        path: '/explore/game/:lang/:game',
        pageBuilder: (c, s) =>
            _page(s, MemoryGameScreen(lang: s.pathParameters['lang']!, game: s.pathParameters['game']!)),
      ),
      GoRoute(
        path: '/explore/tests/:lang',
        pageBuilder: (c, s) => _page(s, TestsScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(
        path: '/explore/test/:lang/:level',
        pageBuilder: (c, s) => _page(
          s,
          LetterTestScreen(lang: s.pathParameters['lang']!, level: int.tryParse(s.pathParameters['level']!) ?? 1),
        ),
      ),
      GoRoute(
        path: '/explore/numbers/:lang',
        pageBuilder: (c, s) => _page(s, NumbersScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(
        path: '/explore/number/:lang/:n',
        pageBuilder: (c, s) =>
            _page(s, NumberScreen(lang: s.pathParameters['lang']!, value: int.tryParse(s.pathParameters['n']!) ?? 0)),
      ),
      GoRoute(
        path: '/explore/math/:lang',
        pageBuilder: (c, s) => _page(s, MathLevelsScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(
        path: '/explore/mathtest/:lang/:level',
        pageBuilder: (c, s) => _page(
          s,
          MathTestScreen(lang: s.pathParameters['lang']!, level: int.tryParse(s.pathParameters['level']!) ?? 1),
        ),
      ),
      GoRoute(
        path: '/explore/spell/:lang',
        pageBuilder: (c, s) => _page(s, SpellScreen(lang: s.pathParameters['lang']!)),
      ),
      GoRoute(path: '/explore/pairs', pageBuilder: (c, s) => _page(s, const WordPairsScreen())),
      GoRoute(path: '/explore/pairs/play', pageBuilder: (c, s) => _page(s, const WordPairsQuizScreen())),
      // My Deen (lib/features/explore/deen_*.dart).
      GoRoute(path: '/explore/deen', pageBuilder: (c, s) => _page(s, const DeenHubScreen())),
      GoRoute(
        path: '/explore/deen/t/:topic',
        pageBuilder: (c, s) => _page(s, DeenTopicScreen(topic: s.pathParameters['topic']!)),
      ),
      GoRoute(path: '/explore/deen/qaida', pageBuilder: (c, s) => _page(s, const QaidaLessonsScreen())),
      GoRoute(path: '/explore/deen/qaida/explore', pageBuilder: (c, s) => _page(s, const QaidaScreen())),
      GoRoute(
        path: '/explore/deen/qaida/:id',
        pageBuilder: (c, s) => _page(s, QaidaLessonScreen(id: s.pathParameters['id']!)),
      ),
      GoRoute(path: '/explore/deen/surahs', pageBuilder: (c, s) => _page(s, const SurahListScreen())),
      GoRoute(
        path: '/explore/deen/surah/:n',
        pageBuilder: (c, s) => _page(s, SurahScreen(number: int.tryParse(s.pathParameters['n']!) ?? 1)),
      ),
      GoRoute(path: '/explore/deen/wudu-game', pageBuilder: (c, s) => _page(s, const WuduGameScreen())),
      GoRoute(path: '/explore/deen/quiz', pageBuilder: (c, s) => _page(s, const DeenQuizScreen())),
      GoRoute(path: '/time-up', pageBuilder: (c, s) => _page(s, const TimeUpScreen())),
      GoRoute(path: '/parent', pageBuilder: (c, s) => _page(s, const ParentScreen())),
    ],
  );
});
