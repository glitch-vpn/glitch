// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show EdgeInsets, Element, Padding, Text;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_tab_strip.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';
import '../../support/standard_routing_host.dart';

/// The framework reports each layout overflow as an exception, and a test
/// stops at the first; this keeps every one a walk raises, with where it was.
final _overflows = <String>[];

void _collect(FlutterErrorDetails details) {
  final message = details.exceptionAsString();
  if (!message.contains('overflowed')) {
    FlutterError.presentError(details);
    return;
  }
  final where =
      details.context?.toDescription() ??
      details.informationCollector
          ?.call()
          .map((node) => node.toDescription())
          .take(2)
          .join(' | ');
  _overflows.add('${message.split('\n').first} ($where)');
}

bool _inTabStrip(Element element) {
  var found = false;
  element.visitAncestorElements((ancestor) {
    found = ancestor.widget is GlitchTabStrip;
    return !found;
  });
  return found;
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late FakeVpnService vpn;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    _overflows.clear();
  });
  tearDown(() => db.close());

  List<Override> settingsOverrides({required bool advanced}) => [
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    preferencesProvider.overrideWith(
      (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
    ),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
  ];

  /// Runs [body] with every overflow it raises kept, and the handler the
  /// binding installed put back before the test ends, as the binding requires.
  Future<void> collectingOverflows(Future<void> Function() body) async {
    final previous = FlutterError.onError;
    FlutterError.onError = _collect;
    try {
      await body();
    } finally {
      FlutterError.onError = previous;
    }
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    // A strip too narrow for its labels shows icons alone, the label a tooltip.
    final labelled = find.text(label);
    await tester.tap(
      (labelled.evaluate().isNotEmpty ? labelled : find.byTooltip(label)).first,
    );
    await pumpFrames(tester);
  }

  Future<void> walkTabs(WidgetTester tester) async {
    final strip = tester.widget<GlitchTabStrip<Object?>>(
      find.byWidgetPredicate((widget) => widget is GlitchTabStrip),
    );
    for (final tab in strip.tabs) {
      await tapTab(tester, tab.label);
    }
  }

  for (final locale in AppLocale.values) {
    for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
      testWidgets('every settings tab fits at ${mode.name} in ${locale.name}', (
        tester,
      ) async {
        await collectingOverflows(() async {
          await pumpScreen(
            tester,
            const SettingsScreen(),
            mode: mode,
            locale: locale,
            overrides: settingsOverrides(
              advanced: mode == ShellMode.desktopAdvanced,
            ),
            settle: false,
            tickersEnabled: true,
          );
          await pumpFrames(tester);
          await walkTabs(tester);
        });

        expect(_overflows, isEmpty);
      });
    }

    testWidgets('standard routing fits at ${ShellMode.desktopSimple.name} in '
        '${locale.name}', (tester) async {
      await collectingOverflows(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopSimple,
          locale: locale,
          size: Size(ShellMode.desktopSimple.frame.width, 2000),
          overrides: [
            ...settingsOverrides(advanced: false),
            ...standardRoutingOverrides(),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await tester.tap(find.text(locale.buildSync().settings.routing.title));
        await pumpFrames(tester);
      });

      expect(_overflows, isEmpty);
    });

    testWidgets('the simple desktop body fits beside an open drawer in '
        '${locale.name}', (tester) async {
      final frame = ShellMode.desktopSimple.frame;
      await collectingOverflows(() async {
        await pumpScreen(
          tester,
          Padding(
            padding: const EdgeInsets.only(right: GlitchDrawer.width),
            child: const SettingsScreen(),
          ),
          mode: ShellMode.desktopSimple,
          locale: locale,
          size: Size(frame.width, 2000),
          overrides: [
            ...settingsOverrides(advanced: false),
            ...standardRoutingOverrides(),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await walkTabs(tester);
        await tapTab(tester, locale.buildSync().settings.routing.title);

        final routing = locale.buildSync().settings.routing;
        final names = {
          routing.addRule,
          routing.mode.proxy,
          routing.mode.direct,
        };
        final cut = [
          for (final element in find.byType(Text).evaluate())
            if (element.renderObject case final RenderParagraph paragraph
                when paragraph.didExceedMaxLines &&
                    (_inTabStrip(element) ||
                        names.contains(paragraph.text.toPlainText())))
              paragraph.text.toPlainText(),
        ];
        expect(cut, isEmpty, reason: 'a label is never cut');
      });

      expect(_overflows, isEmpty);
    });

    testWidgets('advanced routing fits in ${locale.name}', (tester) async {
      await collectingOverflows(() async {
        await pumpScreen(
          tester,
          advancedRoutingPage(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: advancedRoutingOverrides(
            repository: recordingRuleRepository(),
          ),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester, frames: 12);
      });

      expect(_overflows, isEmpty);
    });

    testWidgets('the language and mode panels fit in ${locale.name}', (
      tester,
    ) async {
      await collectingOverflows(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: settingsOverrides(advanced: true),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        final labels = locale.buildSync().settings;
        for (final title in [labels.language.title, labels.mode.title]) {
          await tester.tap(find.text(title).first);
          await pumpFrames(tester, frames: 12);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await pumpFrames(tester, frames: 12);
        }
      });

      expect(_overflows, isEmpty);
    });

    testWidgets('the Info tab strip fits in ${locale.name}', (tester) async {
      await collectingOverflows(() async {
        await pumpScreen(
          tester,
          const ConnectionInfoPage(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: [
            ...inspectorOverrides(vpn),
            connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
              const ConnectionInfo(
                phase: ConnectionPhase.disconnected,
                node: null,
                stats: null,
                ipv4: AddressUnavailable(AddressPhrase.pending),
                ipv6: AddressUnavailable(AddressPhrase.pending),
              ),
            ),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await walkTabs(tester);
      });

      expect(_overflows, isEmpty);
    });
  }
}
