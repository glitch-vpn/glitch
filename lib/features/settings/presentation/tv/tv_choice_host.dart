// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../application/settings_section.dart';

/// The settings whose choice opens in place in the main column (K35).
enum TvSettingsChoice {
  language(SettingsSection.interface),
  theme(SettingsSection.interface),
  connectLook(SettingsSection.interface),
  tlsFingerprint(SettingsSection.connection),
  routingMode(SettingsSection.routing),
  dnsServer(SettingsSection.routing);

  const TvSettingsChoice(this.section);

  /// The section whose row opens it, and whose name the level shows above its
  /// title.
  final SettingsSection section;
}

/// What the main column gives the rows and the levels it opens.
class TvChoiceController {
  TvChoiceController({
    required this.open,
    required this.close,
    required this.rowNode,
  });

  final void Function(TvSettingsChoice choice) open;

  /// Closes the level and puts the D-pad back on the row that opened it. The
  /// future completes once the row holds the focus.
  ///
  /// [report] says what the pick wrote. It runs once the row holds the focus, so
  /// the toast's fall-back lands on the row, and at once where the level has
  /// closed before the write returned.
  final Future<void> Function({VoidCallback? report}) close;

  /// The node of the row that opens [choice], which the level returns to.
  final FocusNode Function(TvSettingsChoice choice) rowNode;
}

class TvChoiceHost extends InheritedWidget {
  const TvChoiceHost({
    required this.controller,
    required super.child,
    super.key,
  });

  final TvChoiceController controller;

  static TvChoiceController of(BuildContext context) {
    final host = context.dependOnInheritedWidgetOfExactType<TvChoiceHost>();
    assert(host != null, 'a TvChoiceHost is above every TV settings level');
    return host!.controller;
  }

  @override
  bool updateShouldNotify(TvChoiceHost oldWidget) => false;
}
