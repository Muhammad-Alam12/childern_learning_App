import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/features/onboarding/onboarding_screen.dart';
import 'package:harf/features/splash/splash_screen.dart';

import '../helpers.dart';

void main() {
  setUp(resetHomeHint);

  testWidgets('first launch: splash, then onboarding creates a child and opens the map', (tester) async {
    final h = await pumpApp(
      tester,
      AppState(settings: AppSettings(uiLocale: 'en')),
      location: '/splash',
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    await settle(tester, 2400);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Reading for ages 3 to 7'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await settle(tester, 600);
    expect(find.text('Which languages will your child learn?'), findsOneWidget);
    await tester.tap(find.text('اردو'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await settle(tester, 600);

    await tester.enterText(find.byType(TextField), 'Sara');
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await settle(tester, 600);
    expect(find.text('All set!'), findsOneWidget);
    await tester.tap(find.text("Let's start!"));
    await settle(tester, 800);

    expect(find.byType(HomeScreen), findsOneWidget);
    final child = h.state.activeChild!;
    expect(child.name, 'Sara');
    expect(child.age, 4);
    expect(child.languages, ['en', 'ur']);
    expect(child.progressFor('en').choiceCount, 2, reason: 'younger children start with 2 choices');
    expect(h.state.settings.onboardingDone, isTrue);
  });
}
