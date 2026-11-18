// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/picked_text_file.dart';
import '../../../data/sources/payload_limit.dart';

part 'config_file_picker.g.dart';

/// Where a config file the user picks comes in. It is the seam a test
/// overrides, as the system's dialog cannot be driven there.
abstract interface class ConfigFilePicker {
  /// The file the user picks: its text, none at all, or one that is no text
  /// the app reads.
  Future<PickedTextFile> pick();
}

class SystemConfigFilePicker implements ConfigFilePicker {
  const SystemConfigFilePicker();

  @override
  Future<PickedTextFile> pick() =>
      pickTextFile(maximumBytes: maximumPayloadBytes);
}

@Riverpod(keepAlive: true)
ConfigFilePicker configFilePicker(Ref ref) => const SystemConfigFilePicker();
