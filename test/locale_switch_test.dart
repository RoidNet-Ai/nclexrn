import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'flow_test.dart' as flow;

void main() {
  testWidgets('switching language in settings updates UI to Arabic',
      (tester) async {
    await tester.pumpWidget(
        await flow.appWith({'onboarded': true, 'paywall_shown': true}));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ابدأ التدريب'), 200);
    expect(find.text('ابدأ التدريب'), findsOneWidget);
  });
}
