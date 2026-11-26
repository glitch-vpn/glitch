// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

/// The advanced Info's Routing Inspector tab as the page builds it: the toolbar
/// across the body over the table and, while a record is open, its details.
class InspectorTab extends StatelessWidget {
  const InspectorTab({this.selected, this.details, super.key});

  final VpnConnEvent? selected;
  final Widget? details;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InfoTabBody(
      toolbar: const InspectorToolbar(),
      table: InspectorView(selected: selected, onSelect: (_) {}),
      details: details,
    ),
  );
}
