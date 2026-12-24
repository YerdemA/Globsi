import '../a11y_checks.dart';

/// Text contrast on every screen. Kept in its own folder because its
/// `flutter_test_config.dart` leaves the app's fonts out: the check reads
/// colors at one pixel per dp, where thin antialiased strokes never reach
/// their real color; the placeholder glyphs are solid blocks.
void main() => accessibilityTests(contrast: true);
