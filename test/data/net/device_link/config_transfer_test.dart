// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/device_link/config_transfer.dart';
import 'package:glitch_vpn/data/sources/config_blob.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/data/sources/incoming_link.dart';
import 'package:glitch_vpn/data/sources/link_parser.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

const _file =
    '[Interface]\r\nAddress = 10.8.0.2/32\r\n'
    '[Peer]\r\nEndpoint = 198.51.100.24:51820\r\n';
const _address = '198.51.100.24:51820';

void main() {
  test('a file name is optional to the original config reader', () {
    final payload = writeConfigTransfer(_file, serverName: 'Home router');
    final legacyImport = importedLinkFrom(payload) as ImportedConfigs;
    final legacyServer = parseConfigBlob(legacyImport.blob).servers.single;
    expect(legacyServer.name, _address);
    expect(legacyServer.protocol, ServerProtocol.wireguard);
    expect(legacyServer.host, '198.51.100.24');
    expect(legacyServer.port, 51820);

    final received = receivedConfigFrom(payload) as IncomingServer;
    expect(received.details.name, 'Home router');
    expect(received.blob, _file);
    expect(received.server.rawLink, _file);
  });

  test('a file from a sender without metadata still opens', () {
    final received = receivedConfigFrom(_file) as IncomingServer;
    expect(received.details.name, _address);
    expect(received.blob, _file);
    expect(received.wireguardConfigName, isNull);
  });

  test('the name stays on one comment line', () {
    final payload = writeConfigTransfer(
      _file,
      serverName: 'Home\n\u202erouter',
    );
    expect(readConfigTransfer(payload), (
      config: _file,
      wireguardConfigName: 'Home router',
    ));
  });

  test('a server name longer than a device name survives the transfer', () {
    const name = 'Home router for the guest apartment above the workshop';
    final payload = writeConfigTransfer(_file, serverName: name);
    final received = receivedConfigFrom(payload) as IncomingServer;
    expect(received.details.name, name);
  });

  test('a file at the link limit is sent without a name', () {
    final config = '$_file#${'a' * (maximumLinkLength - _file.length - 1)}';
    expect(writeConfigTransfer(config, serverName: 'Home router'), config);
    expect(receivedConfigFrom(config), isA<IncomingServer>());
  });
}
