import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart'
    hide GlobalMaterialLocalizations, GlobalWidgetsLocalizations, GlobalCupertinoLocalizations;

import 'core/ads/fullscreen_ads.dart';
import 'core/billing/billing.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/gen/app_localizations.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: ref.read(firstRunProvider).onboarded ? '/' : '/onboarding',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(
        path: '/paywall',
        builder: (_, state) => PaywallPage(
            discount: state.uri.queryParameters['discount'] == '1'),
      ),
      GoRoute(
        path: '/quiz',
        builder: (_, state) => QuizPage(args: state.extra as QuizArgs),
      ),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
    ],
  );
});

class NclexRnApp extends ConsumerWidget {
  const NclexRnApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(_routerProvider);
    // Fullscreen ads: never to a subscriber, app-open only on home.
    final pro = ref.watch(billingProvider).pro;
    FullScreenAds.premium = pro;
    FullScreenAds.canShowAppOpen = () =>
        ref.read(firstRunProvider).onboarded &&
        router.routerDelegate.currentConfiguration.uri.path == '/';
    return MaterialApp.router(
      title: 'NCLEX-RN Prep',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
