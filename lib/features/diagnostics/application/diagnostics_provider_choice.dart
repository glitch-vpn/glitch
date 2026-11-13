// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'diagnostics_provider_choice.g.dart';

/// The provider picked in the diagnostics wizard's first step, by id. Nothing
/// is picked until the user picks: a run starts only from a deliberate choice.
@riverpod
class DiagnosticsProviderChoice extends _$DiagnosticsProviderChoice {
  @override
  int? build() => null;

  void choose(int providerId) => state = providerId;
}
