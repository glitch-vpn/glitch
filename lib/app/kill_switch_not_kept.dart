// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/glitch_toast.dart';
import '../features/settings/application/windows_kill_switch.dart';
import '../i18n/translations.g.dart';

/// NS29: a revert the service reports, including the one 601 it sends at the
/// next open, says the kill switch is off because it was not kept. The user's
/// own Turn off is not that report, so it raises nothing.
class KillSwitchNotKeptListener extends ConsumerWidget {
  const KillSwitchNotKeptListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(windowsKillSwitchProvider, (previous, next) {
      if (!next.notKept || previous?.notKept == true) return;
      GlitchToastMessenger.maybeOf(context)?.show(
        type: GlitchToastType.warning,
        message: context.t.settings.killSwitch.notKept,
      );
    });
    return child;
  }
}
