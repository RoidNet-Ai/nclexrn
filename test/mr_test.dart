import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'flow_test.dart' as flow;

void main() {
  testWidgets('Next-Gen case studies: select, submit, partial credit note shows',
      (tester) async {
    await tester.pumpWidget(
        await flow.appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    final btn = find.textContaining('Next-Gen case studies');
    await tester.scrollUntilVisible(btn, 200);
    await tester.ensureVisible(btn);
    await tester.pumpAndSettle();
    await tester.tap(btn);
    await tester.pumpAndSettle();
    expect(find.text('Select all that apply'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(find.textContaining('Partial credit'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Why each answer?'), 200);
    expect(find.text('Why each answer?'), findsOneWidget);
  });
}
