// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/process_picker_host.dart';
import '../support/pump_screen.dart';
import '../support/read_only_config_editor.dart';
import '../support/screen_reader_tree.dart';

final _binding = ScreenReaderBinding();
final _labels = AppLocale.en.translations;

/// A person at the shell who rests the pointer on everything that has a
/// tooltip, opens every menu and every row that leads somewhere, and walks the
/// keyboard's stops. The tree a screen reader is given is checked after each.
class _Visitor {
  _Visitor(this.tester, this._pointer);

  static Future<_Visitor> withMouse(WidgetTester tester) async {
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(pointer.removePointer);
    await pointer.addPointer(location: Offset.zero);
    return _Visitor(tester, pointer);
  }

  static _Visitor withFinger(WidgetTester tester) => _Visitor(tester, null);

  final WidgetTester tester;
  final TestGesture? _pointer;

  void expectWhole(String after) =>
      expect(_binding.tree.faults, isEmpty, reason: 'after $after');

  Future<void> rest(Finder control, String name) async {
    final at = tester.getCenter(control);
    if (_pointer case final mouse?) {
      await mouse.moveTo(at);
      await pumpFrames(tester, frames: 4);
    } else {
      await longPress(tester, control);
    }
    expectWhole('resting on $name');
  }

  Future<void> press(Finder control, String name) async {
    final at = tester.getCenter(control);
    if (_pointer case final mouse?) {
      await mouse.moveTo(at);
      await pumpFrames(tester, frames: 2);
      await mouse.down(at);
      await mouse.up();
    } else {
      await tester.tapAt(at);
    }
    await pumpFrames(tester);
    expectWhole('a press on $name');
  }

  Future<void> key(LogicalKeyboardKey key, String name) async {
    await tester.sendKeyEvent(key);
    await pumpFrames(tester, frames: 3);
    expectWhole(name);
  }

  /// Esc with the mouse, the system's Back with a finger.
  Future<void> leave(String name) async {
    if (_pointer == null) {
      await tester.binding.handlePopRoute();
    } else {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    }
    await pumpFrames(tester, frames: 16);
    expectWhole('closing $name');
  }

  Future<void> restOnEach(String screen) async {
    final tooltips = find.byType(Tooltip).hitTestable();
    for (var index = 0; index < tooltips.evaluate().length; index++) {
      final tooltip = tooltips.at(index);
      final message = tester.widget<Tooltip>(tooltip).message;
      await rest(tooltip, '«$message» of $screen');
    }
  }

  Future<void> look(
    String screen, {
    LogicalKeyboardKey next = LogicalKeyboardKey.tab,
  }) async {
    await restOnEach(screen);
    for (var stop = 0; stop < 24; stop++) {
      await key(next, 'stop ${stop + 1} on $screen');
    }
    GlitchFocusVisibility.instance.reset();
    await pumpFrames(tester, frames: 2);
    expectWhole('the ring leaving $screen');
  }

  /// [screen] with what opens from it: each ⋮ and each row with a chevron.
  Future<void> explore(String screen) async {
    await look(screen);
    final ways = {
      'menu': find.byType(GlitchOptionsMenu).hitTestable(),
      'row':
          find
              .byWidgetPredicate(
                (widget) =>
                    widget is GlitchSettingsRow &&
                    widget.trail == GlitchRowTrail.link &&
                    widget.onTap != null,
              )
              .hitTestable(),
    };
    for (final MapEntry(key: kind, value: opens) in ways.entries) {
      for (var index = 0; index < opens.evaluate().length; index++) {
        final name = '$kind $index of $screen';
        await press(opens.at(index), name);
        await look(
          name,
          next:
              kind == 'menu'
                  ? LogicalKeyboardKey.arrowDown
                  : LogicalKeyboardKey.tab,
        );
        await leave(name);
      }
    }
  }
}

Finder _destination(ShellDestination destination) =>
    find.bySemanticsLabel(destination.label(_labels)).first;

Future<void> _pumpShell(
  WidgetTester tester, {
  required ShellMode mode,
  required bool advanced,
}) {
  return pumpHome(
    tester,
    mode: mode,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        preferences: preferences(desktopAdvanced: advanced),
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [
              savedServer(1, 'A', favourite: true),
              // Sends in the clear, which the row marks.
              savedServer(
                2,
                'B',
              ).copyWith(rawLink: 'vless://uuid@b.example.com:80#B'),
            ],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Example VPN'),
            servers: [savedServer(3, 'C', providerId: 2, countryCode: 'de')],
          ),
        ],
        subscriptions: {
          2: meteredSubscription(
            2,
            'Example VPN',
            6,
            supportUrl: 'https://example.com/support',
          ),
        },
        notices: [
          announcementNotice(
            providerId: 2,
            text: 'Maintenance: https://example.com/status',
            arrivedAt: DateTime.utc(2026),
          ),
        ],
      ),
    ],
  );
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });
  setUp(_binding.tree.clear);

  for (final (mode, advanced) in const [
    (ShellMode.desktopSimple, false),
    (ShellMode.desktopSimple, true),
    (ShellMode.desktopAdvanced, true),
  ]) {
    testWidgets('a mouse and a keyboard round $mode, advanced: $advanced', (
      tester,
    ) async {
      await _pumpShell(tester, mode: mode, advanced: advanced);
      final visitor = await _Visitor.withMouse(tester);
      visitor.expectWhole('the first frame');

      await visitor.explore('Home');
      final bell = find.bySemanticsLabel(_labels.accessibility.notifications);
      await visitor.press(bell, 'the bell');
      await visitor.look('the notification centre');
      await visitor.leave('the notification centre');
      await visitor.press(_destination(ShellDestination.settings), 'Settings');
      for (final tab in [
        _labels.settings.tab.general,
        if (advanced) _labels.settings.tab.connection,
        _labels.settings.routing.title,
        _labels.settings.tab.about,
      ]) {
        await visitor.press(find.text(tab).first, tab);
        await visitor.explore(tab);
      }
      await visitor.press(_destination(ShellDestination.info), 'Info');
      await visitor.explore('Info');
      await visitor.press(_destination(ShellDestination.home), 'Home');
    });
  }

  testWidgets('a finger round the phone', (tester) async {
    await _pumpShell(tester, mode: ShellMode.mobile, advanced: false);
    final visitor = _Visitor.withFinger(tester);
    visitor.expectWhole('the first frame');

    await visitor.explore('Home');
    for (final destination in [
      ShellDestination.settings,
      ShellDestination.info,
      ShellDestination.home,
    ]) {
      await visitor.press(_destination(destination), destination.name);
      await visitor.explore(destination.name);
    }
  });

  testWidgets(
    'the whole path of a running process',
    (tester) async {
      await openWindowsSplitTunneling(tester);
      final visitor = await _Visitor.withMouse(tester);

      await visitor.press(
        find.text(_labels.settings.routing.appPicker.running),
        'Running',
      );
      expect(find.byType(Tooltip), findsWidgets);
      await visitor.restOnEach('the running processes');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('the folds of a config', (tester) async {
    await pumpScreen(
      tester,
      const ReadOnlyConfigEditor(text: '{\n  "a": {\n    "b": 1\n  }\n}'),
      mode: ShellMode.desktopAdvanced,
      settle: false,
      tickersEnabled: true,
    );
    final visitor = await _Visitor.withMouse(tester);

    expect(find.byType(Tooltip), findsWidgets);
    await visitor.restOnEach('the config');
  });
}
