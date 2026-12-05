// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/main.dart' as app;
import 'package:marionette_flutter/marionette_flutter.dart';

import 'marionette_configuration.dart';

/// Marionette's binding is created first, so the app's own
/// `WidgetsFlutterBinding.ensureInitialized` finds it. Nothing under `lib/`
/// imports the package, so a release build never carries it.
///
/// A fake-provider refresh walk uses `--dart-define=GLITCH_REFRESH_MINUTES=2`
/// on the Flutter command that builds or runs this entrypoint.
Future<void> main() async {
  MarionetteBinding.ensureInitialized(
    glitchMarionetteConfiguration(collectDebugPrint()),
  );
  await app.main();
}
