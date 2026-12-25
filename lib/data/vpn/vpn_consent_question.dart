// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vpn_consent_question.g.dart';

/// The VPN disclosure stands before Android's consent while that consent is
/// not granted.
bool vpnDisclosureDue({required bool asksConsent, required bool granted}) =>
    asksConsent && !granted;

/// The VPN consent's question, one at a time. Holds whether it has stood in
/// this process.
@Riverpod(keepAlive: true)
class VpnConsentQuestion extends _$VpnConsentQuestion {
  var _open = false;

  /// Whether it stands now.
  bool get stands => _open;

  @override
  bool build() => false;

  /// What [question] answers, or false at once while another one stands.
  Future<bool> ask(Future<bool> Function() question) async {
    if (_open) return false;
    _open = true;
    state = true;
    try {
      return await question();
    } finally {
      _open = false;
    }
  }
}
