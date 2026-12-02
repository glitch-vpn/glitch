// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/layout/shell_mode.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import 'shell/shell_mode_provider.dart';

part 'home_style.g.dart';

/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other shell.
@Riverpod(keepAlive: true)
HomeStyle homeStyle(Ref ref) {
  final stored =
      ref.watch(preferencesProvider).value?.homeStyle ?? HomeStyle.button;
  final onDesktop = switch (ref.watch(shellModeProvider)) {
    ShellMode.desktopSimple || ShellMode.desktopAdvanced => true,
    ShellMode.mobile || ShellMode.tablet || ShellMode.television => false,
  };
  return stored == HomeStyle.table && !onDesktop ? HomeStyle.button : stored;
}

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
