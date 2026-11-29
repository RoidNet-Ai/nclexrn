import 'package:nclexrn/core/questions.dart';
import 'package:nclexrn/core/store.dart';
import 'package:nclexrn/core/strings.dart';
import 'package:nclexrn/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('switching language updates visible content', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NclexRnApp(store: await Store.open()));
    await tester.pumpAndSettle();
    for (final l in [...kLocales.skip(1), kLocales.first]) {
      await tester.tap(find.text(localeNames[l]!));
      await tester.pumpAndSettle();
      expect(find.text(S(l).t('app_name')), findsWidgets, reason: 'title in $l');
      expect(find.text(S(l).t('tab_exam')), findsWidgets, reason: 'tab in $l');
    }
  });
}
