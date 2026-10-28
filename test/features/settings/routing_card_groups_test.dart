// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/core/ui/inline_name_field.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/routing_card_host.dart';
import '../../support/routing_fixtures.dart';

const _source = GeoSourceView(
  url: 'https://example.com/geo.dat',
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: null,
);

GeoSettingsState _emptyState(String? geoipUrl, String? geositeUrl) =>
    const GeoSettingsState(geoip: _source, geosite: _source);

RoutingGroupView _group(
  int id, {
  String? label,
  bool isDefault = false,
  int? providerId,
  bool enabled = true,
}) => RoutingGroupView(
  group: RuleGroup(
    id: id,
    providerId: providerId,
    isDefault: isDefault,
    enabled: enabled,
  ),
  label: label,
  rules: const [],
);

final _state = RoutingState(
  groups: [
    _group(1, isDefault: true),
    _group(2, label: 'Work'),
    _group(3, label: 'Streaming', enabled: false),
    _group(4, label: 'Remote rules', providerId: 42),
  ],
);

class _RecordingController extends StaticRoutingController {
  _RecordingController() : super(_state);

  final renamed = <(int, String)>[];
  final deleted = <int>[];
  final switched = <(int, bool)>[];

  @override
  Future<Result<void, RepositoryFailure>> renameGroup(
    int groupId,
    String name, {
    required String defaultGroupTitle,
  }) async {
    renamed.add((groupId, name));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> deleteGroup(int groupId) async {
    deleted.add(groupId);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupEnabled(
    int groupId, {
    required bool enabled,
  }) async {
    switched.add((groupId, enabled));
    return const Ok(null);
  }
}

Finder _menuItem(String label) => find.descendant(
  of: find.byType(GlitchMenuPanel),
  matching: find.text(label),
);

void main() {
  setUpAll(loadAppFonts);

  final translations = AppLocale.en.translations;
  late _RecordingController controller;

  Future<void> pumpCard(WidgetTester tester) async {
    controller = _RecordingController();
    final overrides = <Override>[
      routingControllerProvider.overrideWith(() => controller),
      for (final id in [1, 2, 3, 4])
        geoSettingsControllerProvider(
          groupId: id,
          geoipUrl: null,
          geositeUrl: null,
        ).overrideWith(() => StaticGeoSettingsController(_emptyState)),
      preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
    ];
    await pumpScreen(
      tester,
      framed(routingCard()),
      overrides: overrides,
      // Tall enough for every card of the list to be on screen.
      size: const Size(390, 2400),
      // The menu and the rename field mount through animations that muted
      // tickers never run.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  testWidgets('lists the default group, then every group made from a link in '
      'order, then the providers\'', (tester) async {
    await pumpCard(tester);

    final labels = translations.settings.routing;
    double top(String text) => tester.getTopLeft(find.text(text).first).dy;

    expect(top(labels.userRules), lessThan(top('Work')));
    expect(top('Work'), lessThan(top('Streaming')));
    expect(top('Streaming'), lessThan(top(labels.providerRules)));
    expect(top(labels.providerRules), lessThan(top('Remote rules')));
  });

  testWidgets('offers rename and delete on a linked group alone', (
    tester,
  ) async {
    await pumpCard(tester);

    expect(find.byType(GlitchOptionsMenu), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(translations.accessibility.moreOptions),
      findsNWidgets(2),
    );
  });

  testWidgets('switches a linked group like a provider\'s', (tester) async {
    await pumpCard(tester);

    final toggles = find.byType(GlitchToggle);
    expect(toggles, findsNWidgets(4));
    await tester.tap(toggles.at(2));
    await tester.pump();

    expect(controller.switched, [(3, true)]);
  });

  testWidgets('renames a linked group where its name is', (tester) async {
    await pumpCard(tester);

    await tester.tap(find.byType(GlitchOptionsMenu).first);
    await tester.pumpAndSettle();
    await tester.tap(_menuItem(translations.home.rename));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(InlineNameField),
        matching: find.byType(EditableText),
      ),
      'Office',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(controller.renamed, [(2, 'Office')]);
  });

  testWidgets('asks before deleting, and deletes on the verb', (tester) async {
    await pumpCard(tester);

    await tester.tap(find.byType(GlitchOptionsMenu).first);
    await tester.pumpAndSettle();
    await tester.tap(_menuItem(translations.home.delete));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GlitchDialog),
        matching: find.text(translations.settings.routing.deleteGroupTitle),
      ),
      findsOneWidget,
    );
    expect(controller.deleted, isEmpty);

    await tester.tap(find.text(translations.common.cancel));
    await tester.pumpAndSettle();
    expect(controller.deleted, isEmpty);

    await tester.tap(find.byType(GlitchOptionsMenu).first);
    await tester.pumpAndSettle();
    await tester.tap(_menuItem(translations.home.delete));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(GlitchButton, translations.home.delete),
    );
    await tester.pumpAndSettle();

    expect(controller.deleted, [2]);
  });
}
