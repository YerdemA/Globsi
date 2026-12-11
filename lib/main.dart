import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/app.dart';
import 'package:globsi/app/app_info.dart';
import 'package:globsi/core/ads/ad_history.dart';
import 'package:globsi/core/ads/ad_platform.dart'
    if (dart.library.js_interop) 'package:globsi/core/ads/ad_platform_web.dart';
import 'package:globsi/core/ads/ad_service.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/sound/sound_platform.dart'
    if (dart.library.js_interop) 'package:globsi/core/sound/sound_platform_web.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(dataLicenses);
  final prefs = await SharedPreferences.getInstance();
  final adHistory = AdHistory(prefs);
  await adHistory.startSession();
  final ads = createAdService(adHistory);
  final sounds = createSoundPlayer()
    ..load([for (final s in Sfx.values) s.asset]);
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        adServiceProvider.overrideWithValue(ads),
        soundPlayerProvider.overrideWithValue(sounds),
      ],
      child: const GlobsiApp(),
    ),
  );
  // Consent and the ads SDK start in the background; nothing waits on them.
  unawaited(ads.initialize());
}
