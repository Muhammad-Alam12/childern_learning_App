import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
const childRoutes = ['/home', '/lesson', '/stickers', '/garden'];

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
    child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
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
        pageBuilder: (c, s) => _page(s, LessonScreen(lang: s.pathParameters['lang']!, nodeId: s.pathParameters['node']!)),
      ),
      GoRoute(path: '/stickers', pageBuilder: (c, s) => _page(s, const StickerBookScreen())),
      GoRoute(path: '/garden', pageBuilder: (c, s) => _page(s, const GardenScreen())),
      GoRoute(path: '/time-up', pageBuilder: (c, s) => _page(s, const TimeUpScreen())),
      GoRoute(path: '/parent', pageBuilder: (c, s) => _page(s, const ParentScreen())),
    ],
  );
});
