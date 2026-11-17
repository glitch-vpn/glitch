// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';

import 'pump_screen.dart';

Future<void> markFavourite(AppDatabase db, String name) =>
    (db.update(db.servers)..where(
      (table) => table.name.equals(name),
    )).write(const ServersCompanion(favourite: Value(true)));

/// The star of a server line or row: the toggle button inside [line].
Finder favouriteStarIn(Finder line) => find.descendant(
  of: line,
  matching: find.byWidgetPredicate(
    (widget) => widget is GlitchButton && widget.on != null,
  ),
);

/// The groups a screen reads, pushed again from the store after a write: the
/// harness's groups are a plain stream, and the store's own streams would
/// outlive the tree. [containerOf] finds the tree's container once it is
/// pumped.
class LiveGroups {
  LiveGroups(this.containerOf);

  final ProviderContainer Function(WidgetTester tester) containerOf;
  final stream = StreamController<List<ProviderWithServers>>();

  Future<void> push(WidgetTester tester) async {
    final groups =
        await containerOf(
          tester,
        ).read(configRepositoryProvider).loadProviders();
    stream.add(groups);
    await pumpFrames(tester);
  }
}

/// The opacity a hidden-at-rest [star] is drawn at.
double starOpacity(WidgetTester tester, Finder star) =>
    tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: star, matching: find.byType(AnimatedOpacity)).first,
        )
        .opacity;
