// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/net/device_link/link_address.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/net/device_link/link_listener.dart';
import '../../data/net/device_link/link_name.dart';
import '../result.dart';

part 'link_sender.g.dart';

/// Opens the listener that hands one payload to a phone or computer which
/// proved the code: on this device's LAN address, naming this device to it.
/// The listener asks the `outgoing` it is given only then. It is the seam a
/// test overrides, since a listener binds a socket.
typedef LinkSenderOpener =
    Future<Result<ListeningLink<LinkSent>, LinkFailure>> Function(
      LinkOutgoing outgoing,
    );

@Riverpod(keepAlive: true)
LinkSenderOpener linkSenderOpener(Ref ref) => (outgoing) async {
  final address = await findLinkAddress();
  if (address == null) return const Err(LinkCannotListen());
  return LinkListener.send(
    address: address,
    ownName: await platformDeviceName(),
    outgoing: outgoing,
  );
};
