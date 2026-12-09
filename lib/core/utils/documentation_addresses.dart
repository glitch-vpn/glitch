// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Addresses a tap hands to the system, or a television writes out. The app
/// never opens a connection to them.
abstract final class DocumentationAddresses {
  /// The documentation the add-config flow opens.
  static const docsHost = 'glitch-vpn.github.io/docs';
  static const docsUrl = 'https://$docsHost';

  /// The repository. «Source code» opens it at the running version's tag.
  static const sourceRepositoryUrl = 'https://github.com/glitch-vpn/glitch';

  /// The community group. About hands [communityGroupUrl] to the system; a
  /// television writes [communityGroupShown].
  static const communityGroupUrl = 'https://t.me/glitch_vpn_client';

  /// The host and path of [communityGroupUrl].
  static String get communityGroupShown {
    final address = Uri.parse(communityGroupUrl);
    return '${address.host}${address.path}';
  }
}
