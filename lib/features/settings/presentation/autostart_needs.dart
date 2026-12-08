// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../data/vpn/autostart_permissions.dart';
import '../../../i18n/translations.g.dart';

/// What a permission row draws from its read.
///
/// A read with no value yet leaves the row absent. A read that is running
/// again keeps [value], including across a resume. A read that failed is
/// unreadable: [value] is empty, and the row opens the way to grant it.
class ShownPermission<T> {
  const ShownPermission({
    required this.value,
    required this.pending,
    required this.failed,
  });

  final T? value;

  /// No answer yet, and none to keep. The row stays as it was: not drawn.
  final bool pending;

  /// The read did not answer. [value] is empty.
  final bool failed;

  static ShownPermission<T> from<T>(AsyncValue<T?> read) {
    if (read.isLoading && !read.hasValue) {
      // A read that failed and runs again stays failed until it answers.
      return ShownPermission(
        value: null,
        pending: !read.hasError,
        failed: read.hasError,
      );
    }
    if (read.isLoading) {
      return ShownPermission(value: read.value, pending: false, failed: false);
    }
    if (read.hasError) {
      return const ShownPermission(value: null, pending: false, failed: true);
    }
    return ShownPermission(
      value: read.requireValue,
      pending: false,
      failed: false,
    );
  }
}

/// A permission's state under Start automatically: the word, and whether it is
/// granted. Granted is a fact. Anything else, including a read that did not
/// answer, keeps the tunnel from coming back and is the way to grant it.
typedef AutostartState = ({String text, bool granted});

AutostartState vpnAccessState(Translations t, bool? consent) {
  final words = t.settings.autostart;
  return switch (consent) {
    true => (text: words.vpnAccess.allowed, granted: true),
    false => (text: words.vpnAccess.notAllowed, granted: false),
    null => (text: words.unreadable, granted: false),
  };
}

AutostartState batteryUsageState(Translations t, VpnBatteryState? battery) {
  final words = t.settings.autostart.batteryUsage;
  return switch (battery) {
    VpnBatteryState.unrestricted => (text: words.unrestricted, granted: true),
    VpnBatteryState.optimized => (text: words.optimized, granted: false),
    VpnBatteryState.restricted => (text: words.restricted, granted: false),
    null => (text: t.settings.autostart.unreadable, granted: false),
  };
}

AutostartState notificationsState(Translations t, bool? allowed) {
  final words = t.settings.autostart;
  return switch (allowed) {
    true => (text: words.on, granted: true),
    false => (text: words.off, granted: false),
    null => (text: words.unreadable, granted: false),
  };
}

AutostartState xiaomiAutostartState(Translations t, XiaomiAutostart value) {
  final words = t.settings.autostart;
  return switch (value) {
    XiaomiAutostart.on => (text: words.on, granted: true),
    XiaomiAutostart.off => (text: words.off, granted: false),
    XiaomiAutostart.unknown => (text: words.unreadable, granted: false),
  };
}
