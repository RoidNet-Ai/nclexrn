import 'package:material_ui/material_ui.dart';
import 'package:nclexrn/core/store.dart';
import 'package:nclexrn/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Next-Gen practice: select, submit, partial credit note shows',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await Store.open();
    await tester.pumpWidget(NclexRnApp(store: store));
    final btn = find.text('Next-Gen practice');
    await tester.ensureVisible(btn);
    await tester.pumpAndSettle();
    await tester.tap(btn);
    await tester.pumpAndSettle();
    // A multiple-response item shows checkboxes and a disabled submit.
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.text('Submit'), findsOneWidget);
    // Pick two options, then submit.
    await tester.tap(find.byType(CheckboxListTile).at(0));
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    // After submit the partial-credit note and Next button appear.
    expect(find.textContaining('partial credit'), findsWidgets);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
    final seen = ['sf', 'ba', 'ph', 'pa', 'ex'].fold<int>(0, (a, t) => a + store.seen(t));
    expect(seen, 1);
  });

  testWidgets('exam tab shows real-exam facts card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NclexRnApp(store: await Store.open()));
    await tester.tap(find.text('Mock exam'));
    await tester.pumpAndSettle();
    expect(find.textContaining('85 to 150 items'), findsOneWidget);
  });
}
