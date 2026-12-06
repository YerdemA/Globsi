import 'package:globsi/core/ads/ad_config.dart';
import 'package:globsi/core/ads/ad_history.dart';
import 'package:globsi/core/ads/ad_service.dart';
import 'package:globsi/core/ads/google_ad_service.dart';

/// Android and iOS: AdMob with the consent flow. The web build uses
/// `ad_platform_web.dart` instead, so the ads SDK is not compiled there.
AdService createAdService(AdHistory history) =>
    GoogleAdService(history, policy: AdConfig.interstitialPolicy);
