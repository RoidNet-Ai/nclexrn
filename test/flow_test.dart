import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nclexrn/app.dart';
import 'package:nclexrn/core/billing/billing.dart';
import 'package:nclexrn/core/billing/store.dart';
import 'package:nclexrn/core/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeStore implements StoreGateway {
  FakeStore({this.pro = false});
  bool pro;
  @override
  bool get configured => true;
  @override
  Future<void> configure() async {}
  @override
  Future<bool> hasEntitlement() async => pro;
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
  Future<PurchaseOutcome> buy(StorePlan plan) async {
    pro = true;
    return PurchaseOutcome.success;
  }

  @override
  Future<bool> restore() async => pro;
  @override
  void onEntitlementChanged(void Function(bool pro) listener) {}
}

Future<Widget> appWith(Map<String, Object> values, {FakeStore? store}) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      storeGatewayProvider.overrideWithValue(store ?? FakeStore()),
    ],
    child: const NclexRnApp(),
  );
}


Future<void> answerFirst(WidgetTester tester) async {
  if (find.byType(Checkbox).evaluate().isNotEmpty) {
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Submit'), 200);
    await tester.ensureVisible(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
  } else {
    await tester.ensureVisible(find.byKey(const ValueKey('choice-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('choice-0')));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('onboarding then paywall once, close shows discount, close goes home',
      (tester) async {
    await tester.pumpWidget(await appWith({}));
    await tester.pumpAndSettle();
    expect(find.text('Start your patient rounds'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Open every question'), findsWidgets);
    expect(find.text('\$54.99'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('One-time discount'), findsWidgets);
    expect(find.text('\$39.99'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.textContaining('free of'), findsWidgets);
  });

  testWidgets('home shows free counts, locks and rewarded entry',
      (tester) async {
    await tester.pumpWidget(
        await appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    expect(find.textContaining('patient rounds'), findsWidgets);
    expect(find.textContaining('Room 1'), findsWidgets);
    expect(find.textContaining('locked'), findsWidgets);
    expect(find.textContaining('Watch a video'), findsWidgets);
  });

  testWidgets('practice answer shows rationales and Next', (tester) async {
    await tester.pumpWidget(
        await appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Start practice'), 200);
    await tester.ensureVisible(find.text('Start practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of'), findsOneWidget);
    await answerFirst(tester);
    await tester.scrollUntilVisible(find.text('Why each answer?'), 200);
    await tester.ensureVisible(find.text('Why each answer?'));
    expect(find.text('Why each answer?'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Next'), 200);
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('tapping a topic card opens its questions at once',
      (tester) async {
    await tester.pumpWidget(
        await appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('topic-card-sf')), 200);
    await tester.ensureVisible(find.byKey(const ValueKey('topic-card-sf')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('topic-card-sf')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of'), findsOneWidget);
    await answerFirst(tester);
    await tester.scrollUntilVisible(find.text('Why each answer?'), 200);
    expect(find.text('Why each answer?'), findsOneWidget);
  });

  testWidgets('exam tab shows target and real exam facts', (tester) async {
    await tester.pumpWidget(
        await appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mock exam'));
    await tester.pumpAndSettle();
    expect(find.textContaining('70%'), findsWidgets);
    expect(find.textContaining('85 to 150'), findsWidgets);
  });

  testWidgets('pro user sees no locks or rewarded entry', (tester) async {
    await tester.pumpWidget(await appWith(
      {'onboarded': true, 'paywall_shown': true},
      store: FakeStore(pro: true),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Watch a video'), findsNothing);
    expect(find.textContaining('locked'), findsNothing);
  });
}
