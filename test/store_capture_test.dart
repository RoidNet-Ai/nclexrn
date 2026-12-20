// App Store capture generator (not part of the default test run).
//   flutter test test/store_capture_test.dart --update-goldens
// Writes store_captures/question_<lang>.png at 1170x2532: one practice question
// answered, with the explanation open. Copy to store/ios/captures/<lang>.png.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nclexrn/core/questions.dart';
import 'package:nclexrn/core/state/app_state.dart';
import 'package:nclexrn/core/theme/app_theme.dart';
import 'package:nclexrn/features/quiz/quiz_page.dart';
import 'package:nclexrn/l10n/gen/app_localizations.dart';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await icons.load();
  for (final w in ['Regular', 'Bold']) {
    final loader = FontLoader('Almarai')
      ..addFont(
        File('assets/fonts/Almarai-$w.ttf')
            .readAsBytes()
            .then((b) => ByteData.view(b.buffer)),
      );
    await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('store capture: question $lang', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final q = bankEn.first;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appTheme(Brightness.light),
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(
              body: QuizPage(
                args: QuizArgs(
                  items: const [QuizItem(0)],
                  mode: QuizMode.practice,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(q.choices[q.answer]).first);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('store_captures/question_$lang.png'),
      );
    });
  }
}
