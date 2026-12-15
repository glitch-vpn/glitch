// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../data/db/app_database.dart';
import '../../data/server_display_name.dart';
import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import 'select_server_button.dart';

/// F5 for a choice of server: the server it names, a balancer's Auto, or
/// [emptyTitle] while nothing is chosen. The home and the settings that take a
/// server draw a selection through it, so the three forms read alike.
class SelectionServerButton extends StatelessWidget {
  const SelectionServerButton({
    required this.mode,
    required this.server,
    required this.balancer,
    required this.providerName,
    required this.autoPingMilliseconds,
    required this.emptyTitle,
    required this.onPressed,
    this.plate = false,
    super.key,
  });

  final ShellMode mode;

  /// The node to name; null when a balancer or nothing is chosen.
  final SavedServer? server;

  /// Auto chose, or is to choose, the node: the button says so.
  final bool balancer;

  /// The provider named under the title; null for Auto across providers.
  final String? providerName;

  /// The best ping of the pool Auto picks among.
  final int? autoPingMilliseconds;
  final String emptyTitle;
  final VoidCallback onPressed;
  final bool plate;

  @override
  Widget build(BuildContext context) => switch ((server, balancer)) {
    (final SavedServer saved, _) => SelectServerButton(
      mode: mode,
      title: serverDisplayName(saved),
      countryCode: saved.countryCode,
      provider: providerName,
      autoPicked: balancer,
      serverId: saved.id,
      pingMilliseconds: saved.lastPingMs,
      plate: plate,
      onPressed: onPressed,
    ),
    (_, true) => SelectServerButton(
      mode: mode,
      title: context.t.serverSelection.auto.title,
      provider: providerName,
      autoPicked: true,
      balancing: true,
      pingMilliseconds: autoPingMilliseconds,
      plate: plate,
      onPressed: onPressed,
    ),
    _ => SelectServerButton(
      mode: mode,
      title: emptyTitle,
      showsPing: false,
      plate: plate,
      onPressed: onPressed,
    ),
  };
}
