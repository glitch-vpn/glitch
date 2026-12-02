// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/ui/connect_look.dart';
import '../core/ui/connect_looks/mascot_look.dart';
import '../core/ui/connect_looks/power_comet_look.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import 'shell/shell_mode_provider.dart';

part 'connect_look_provider.g.dart';

/// What Connect on Home wears: the look [connectLookChoiceProvider] names. A
/// new look is chosen here and nowhere else; Reduce motion stills the look
/// without replacing it.
@riverpod
ConnectLook connectLook(Ref ref) => switch (ref.watch(
  connectLookChoiceProvider,
)) {
  ConnectLookChoice.glitchDog => const MascotLook(),
  ConnectLookChoice.powerComet => const PowerCometLook(),
};

/// The connect button's look in force (K43): the stored choice, else the
/// platform's default, [ConnectLookChoice.powerComet] on the television and
/// [ConnectLookChoice.glitchDog] elsewhere.
@Riverpod(keepAlive: true)
ConnectLookChoice connectLookChoice(Ref ref) {
  final stored = ref.watch(preferencesProvider).value?.connectLook;
  if (stored != null) return stored;
  return ref.watch(shellModeProvider).isTelevision
      ? ConnectLookChoice.powerComet
      : ConnectLookChoice.glitchDog;
}
