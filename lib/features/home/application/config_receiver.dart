// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/net/device_link/link_address.dart';
import '../../../data/net/device_link/link_failure.dart';
import '../../../data/net/device_link/link_listener.dart';
import '../../../data/net/device_link/link_name.dart';
import '../../../data/sources/incoming_link.dart';

part 'config_receiver.g.dart';

/// Opens the listener a config arrives at: on this device's LAN address,
/// naming this device to the sender. It is the seam a test overrides, since a
/// listener binds a socket.
typedef ConfigReceiverOpener = ListeningLinkOpener<LinkReceived>;

typedef ReceivedConfigReader = Future<IncomingLink> Function(String text);

@Riverpod(keepAlive: true)
ReceivedConfigReader receivedConfigReader(Ref ref) => readReceivedConfig;

@Riverpod(keepAlive: true)
ConfigReceiverOpener configReceiverOpener(Ref ref) => () async {
  final address = await findLinkAddress();
  if (address == null) return const Err(LinkCannotListen());
  return LinkListener.receive(
    address: address,
    ownName: await platformDeviceName(),
  );
};
