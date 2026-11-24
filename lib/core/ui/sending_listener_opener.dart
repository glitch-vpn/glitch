// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/net/device_link/link_address.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/net/device_link/link_listener.dart';
import '../../data/net/device_link/link_name.dart';
import '../result.dart';

part 'sending_listener_opener.g.dart';

/// Finds this device's LAN address and name and opens the listener that
/// sends, as [SendingListenerOpener] says.
@Riverpod(keepAlive: true)
SendingListenerOpener sendingListenerOpener(Ref ref) => (outgoing) async {
  final address = await findLinkAddress();
  if (address == null) return const Err(LinkCannotListen());
  return LinkListener.send(
    address: address,
    ownName: await platformDeviceName(),
    outgoing: outgoing,
  );
};
