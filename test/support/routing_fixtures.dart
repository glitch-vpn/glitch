// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';

/// A [RoutingController] stood in with a fixed state, so a test reads its
/// delivered groups without opening the encrypted store the real controller
/// builds from. Defaults to no groups.
class StaticRoutingController extends RoutingController {
  StaticRoutingController([this._value = const RoutingState(groups: [])]);

  final RoutingState _value;

  @override
  Stream<RoutingState> build() => Stream.value(_value);
}

/// The base64 header example of `docs/providers/routing.md`, verbatim. Decodes
/// to a native profile named `example-rules` with two direct rules.
const nativeRoutingBase64 =
    'ewogICJuYW1lIjogImV4YW1wbGUtcnVsZXMiLAogICJkaXJlY3QiOiBbImdlb3NpdGU6Y2F0'
    'ZWdvcnktcnUiLCAiZ2VvaXA6cnUiXQp9';

String routingProfile(String json) => base64.encode(utf8.encode(json));
