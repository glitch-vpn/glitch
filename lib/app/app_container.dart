// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/data_providers.dart';

/// The composition root: the one place the overrides every entry point needs
/// are listed, shared by the UI and by the isolate Android starts for a
/// system-started tunnel.
Future<ProviderContainer> appContainer() async {
  final info = await PackageInfo.fromPlatform();
  return ProviderContainer(
    overrides: [appVersionProvider.overrideWithValue(info.version)],
  );
}
