import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/time/usage_ticker.dart';
import 'l10n/gen/app_localizations.dart';

const supportedUiLanguages = ['en', 'ur', 'ar'];

/// The interface language: the grown-up's choice, else the phone's, else English.
String effectiveUiLocale(String? chosen) {
  if (chosen != null && supportedUiLanguages.contains(chosen)) return chosen;
  final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return supportedUiLanguages.contains(device) ? device : 'en';
}

class HarfApp extends ConsumerWidget {
  const HarfApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = effectiveUiLocale(ref.watch(appProvider.select((s) => s.settings.uiLocale)));
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Harf',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(code),
      locale: Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => UsageTicker(child: child ?? const SizedBox.shrink()),
    );
  }
}
