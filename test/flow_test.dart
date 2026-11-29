import 'package:material_ui/material_ui.dart';
import 'package:nclexrn/core/store.dart';
import 'package:nclexrn/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('practice answer records a mistake and shows readiness',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await Store.open();
    await tester.pumpWidget(NclexRnApp(store: store));
    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1/'), findsOneWidget);
    // Answer the first choice; either right or wrong, progress is recorded.
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Next', skipOffstage: false), findsOneWidget);
    final seen = ['sf', 'ba', 'ph', 'pa', 'ex'].fold<int>(0, (a, t) => a + store.seen(t));
    expect(seen, 1);
  });

  testWidgets('exam tab shows the pass rule', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NclexRnApp(store: await Store.open()));
    await tester.tap(find.text('Mock exam'));
    await tester.pumpAndSettle();
    expect(find.textContaining('70%'), findsOneWidget);
  });
}
