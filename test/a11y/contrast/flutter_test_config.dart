import 'dart:async';

/// Replaces the config of the parent folder: no fonts are loaded here.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await testMain();
}
