import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/ads_init.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Consent/ATT/SDK init runs without blocking first frame; every failure
  // is a logged state and the app runs with ads off.
  AdsInit.start().then((_) => FullScreenAds.start());
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const NclexRnApp(),
  ));
}
