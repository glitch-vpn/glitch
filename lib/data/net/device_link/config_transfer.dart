// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../core/utils/untrusted_input.dart';
import '../../sources/link_parser.dart';

const _serverNamePrefix = '# Glitch VPN server name: ';

/// A comment carries a file's name in the config payload without changing
/// how peers that only understand WireGuard INI read it.
String writeConfigTransfer(String config, {required String serverName}) {
  if (!isRawWireguardConfig(config)) return config;
  final name = displayedText(serverName);
  if (name.isEmpty) return config;
  final nameComment = '$_serverNamePrefix$name\n';
  return nameComment.length + config.length <= maximumLinkLength
      ? '$nameComment$config'
      : config;
}

({String config, String? wireguardConfigName}) readConfigTransfer(
  String payload,
) {
  final unnamed = (config: payload, wireguardConfigName: null);
  if (!payload.startsWith(_serverNamePrefix)) return unnamed;
  final end = payload.indexOf('\n', _serverNamePrefix.length);
  if (end < 0 || end - _serverNamePrefix.length > maximumDisplayedText) {
    return unnamed;
  }
  final config = payload.substring(end + 1);
  if (!isRawWireguardConfig(config)) return unnamed;
  final name = displayedText(payload.substring(_serverNamePrefix.length, end));
  return (config: config, wireguardConfigName: name.isEmpty ? null : name);
}
