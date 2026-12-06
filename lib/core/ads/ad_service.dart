import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A loaded banner ready to be placed.
class LoadedBanner {
  new({required this.widget, required this.height, this.dispose});

  final Widget widget;
  final double height;
  final VoidCallback? dispose;
}

/// Everything the UI needs from ads. Every method returns quickly and never
/// throws: a missing or failed ad must not hold up or break the app (§8).
abstract class AdService {
  /// Becomes true once consent allows requesting ads.
  ValueListenable<bool> get canRequestAds;

  /// Whether Settings must offer "Privacy options" (EU/UK users).
  ValueListenable<bool> get privacyOptionsRequired;

  /// Gathers consent and starts the ads SDK. Fire and forget at startup.
  Future<void> initialize();

  Future<void> showPrivacyOptions();

  /// An adaptive banner for [width] logical pixels, or `null` (disabled,
  /// no consent, or failed to load).
  Future<LoadedBanner?> loadBanner(double width);

  /// The round summary is visible: preload a full-screen ad if one may be
  /// shown when the user leaves it.
  void prepareInterstitial(int roundsCompleted);

  /// The user leaves the round summary: show the full-screen ad if it is
  /// loaded and allowed. Does not wait for it.
  void onLeaveSummary(int roundsCompleted);
}

/// No ads at all (tests, and release builds without ad unit IDs).
class NoAdService implements AdService {
  @override
  final ValueListenable<bool> canRequestAds = ValueNotifier(false);

  @override
  final ValueListenable<bool> privacyOptionsRequired = ValueNotifier(false);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showPrivacyOptions() async {}

  @override
  Future<LoadedBanner?> loadBanner(double width) async => null;

  @override
  void prepareInterstitial(int roundsCompleted) {}

  @override
  void onLeaveSummary(int roundsCompleted) {}
}

/// Overridden in `main` with the platform's service (`createAdService`).
final adServiceProvider = Provider<AdService>((ref) => NoAdService());
