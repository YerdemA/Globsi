import 'package:globsi/core/ads/ad_history.dart';
import 'package:globsi/core/ads/ad_service.dart';

/// The web version has no ads (AdMob supports only Android and iOS), and so
/// no consent form either.
AdService createAdService(AdHistory history) => NoAdService();
