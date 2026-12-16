import 'dart:async';

import 'package:seerah_app/core/premium/premium_access.dart';

/// Runs before every test file. Premium is open by default in tests, so the
/// older tests keep testing what they were written for. The Premium tests
/// turn it on for themselves.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  PremiumConfig.enforced = false;
  await testMain();
}
