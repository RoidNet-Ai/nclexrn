// Store screenshot harness. Run with:
//   STORE_SHOTS=1 flutter test test/screenshot_test.dart --update-goldens
// Frames land in test/screenshots/<lang>/.
//
// The language list is the app's own (AppLocalizations.supportedLocales) and
// the language itself comes from the app's own localeProvider, read out of the
// same preferences the app reads. A harness that keeps its own list drifts the
// moment a language is added, and then it renders one language and files it
// under the name of another.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nclexrn/core/billing/billing.dart';
import 'package:nclexrn/core/answer_layout.dart';
import 'package:nclexrn/core/billing/store.dart';
import 'package:nclexrn/core/state/app_state.dart';
import 'package:nclexrn/core/theme/app_theme.dart';
import 'package:nclexrn/features/home/home_page.dart';
import 'package:nclexrn/features/onboarding/onboarding_page.dart';
import 'package:nclexrn/features/paywall/paywall_page.dart';
import 'package:nclexrn/features/quiz/quiz_page.dart';
import 'package:nclexrn/features/settings/settings_page.dart';
import 'package:nclexrn/l10n/gen/app_localizations.dart';

class _FakeStore implements StoreGateway {
  @override
  bool get configured => true;
  @override
  Future<void> configure() async {}
  @override
  Future<bool> hasEntitlement() async => false;
  @override
  Future<StoreOfferings?> loadOfferings() async => const StoreOfferings(
        plans: [
          StorePlan(id: 'x.pro_weekly', kind: 'pro_weekly', priceString: '\$2.99'),
          StorePlan(id: 'x.pro_monthly', kind: 'pro_monthly', priceString: '\$7.99'),
          StorePlan(id: 'x.pro_yearly', kind: 'pro_yearly', priceString: '\$54.99'),
          StorePlan(id: 'x.pro_lifetime', kind: 'pro_lifetime', priceString: '\$79.99'),
        ],
        welcome: [
          StorePlan(id: 'x.pro_yearly_discount', kind: 'pro_yearly_discount', priceString: '\$39.99'),
          StorePlan(id: 'x.pro_lifetime_discount', kind: 'pro_lifetime_discount', priceString: '\$59.99'),
        ],
      );
  @override
  Future<PurchaseOutcome> buy(StorePlan plan) async => PurchaseOutcome.success;
  @override
  Future<bool> restore() async => false;
  @override
  void onEntitlementChanged(void Function(bool pro) listener) {}
}

/// MaterialApp.locale is read from the same provider the app reads, so a frame
/// cannot be in a language the app would not show.
class _Host extends ConsumerWidget {
  const _Host(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: appTheme(Brightness.light),
      home: child,
    );
  }
}

Future<void> _fonts() async {
  for (final w in ['Regular', 'Bold']) {
    final l = FontLoader('Almarai')
      ..addFont(File('assets/fonts/Almarai-$w.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)));
    await l.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(File('test/fonts/MaterialIcons-Regular.otf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)));
  await icons.load();
}

Future<Widget> _app(String lang, Widget page) async {
  SharedPreferences.setMockInitialValues({
    'locale': lang,
    'onboarded': true,
    'paywall_shown': true,
  });
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      storeGatewayProvider.overrideWithValue(_FakeStore()),
    ],
    child: _Host(page),
  );
}

const _quiz = QuizPage(
  args: QuizArgs(items: [QuizItem(0), QuizItem(1), QuizItem(2)], mode: QuizMode.practice),
);

// The screens the store set names and the harness did not reach. QuizPage takes its
// mode as an argument, so exam and review are a constructor away - no device needed.
const _exam = QuizPage(
  args: QuizArgs(items: [QuizItem(0), QuizItem(1), QuizItem(2), QuizItem(3)], mode: QuizMode.exam),
);
const _review = QuizPage(
  args: QuizArgs(items: [QuizItem(0), QuizItem(1)], mode: QuizMode.review),
);
const _nextgen = QuizPage(
  args: QuizArgs(items: [QuizItem(1000), QuizItem(1001)], mode: QuizMode.practice),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final enabled = Platform.environment['STORE_SHOTS'] == '1';

  // The answer layout is permuted per launch, so a capture run has to pin it or
  // every run writes different pixels for the same screen.
  pinLaunchSeed(20261224);

  setUpAll(() async {
    if (enabled) await _fonts();
  });

  for (final lang in AppLocalizations.supportedLocales.map((l) => l.languageCode)) {
    // The body used to start `if (!enabled) return;`, which reports as a pass
    // with no frame compared. A skip is the same decision, reported.
    testWidgets('screenshots $lang', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      Future<void> shoot(String name, Widget page) async {
        await tester.pumpWidget(await _app(lang, page));
        await tester.pumpAndSettle();
        await expectLater(
            find.byType(MaterialApp), matchesGoldenFile('screenshots/$lang/$name.png'));
      }

      await shoot('01-onboarding', const OnboardingPage());
      await shoot('02-paywall', const PaywallPage(discount: false));
      await shoot('04-home', const HomePage());
      await shoot('09-quiz', _quiz);
      await shoot('11-settings', const SettingsPage());
      await shoot('07-exam', _exam);
      await shoot('03-nextgen', _nextgen);
      await shoot('05-review', _review);

      // The exam with the clock running: a real timer, so pump it rather than
      // pretending a second passed.
      await tester.pumpWidget(await _app(lang, _exam));
      await tester.pump(const Duration(seconds: 90));
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('screenshots/$lang/08-exam-running.png'));

      // Answered, so the rationale is on screen: the frame that shows a
      // reason for every answer.
      await tester.pumpWidget(await _app(lang, _quiz));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('choice-0')));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('screenshots/$lang/10-rationale.png'));
    }, skip: !enabled);
  }
}
