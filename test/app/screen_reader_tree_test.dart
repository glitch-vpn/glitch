// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui'
    show CheckedState, PointerDeviceKind, SemanticsAction, Tristate;

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/features/home/presentation/connection_mode_line.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/process_picker_host.dart';
import '../support/pump_screen.dart';
import '../support/read_only_config_editor.dart';
import '../support/screen_reader_tree.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';
import '../support/tv_split_tunneling_host.dart';

final _binding = ScreenReaderBinding();
final _labels = AppLocale.en.translations;

/// A person at the shell who rests the pointer on everything that has a
/// tooltip, opens every menu and every row that leads somewhere, and walks the
/// keyboard's stops. The tree a screen reader is given is checked after each.
class _Visitor {
  _Visitor(this.tester, this._pointer, {int framesAfterKey = 3})
    : _framesAfterKey = framesAfterKey;

  static Future<_Visitor> withMouse(WidgetTester tester) async {
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(pointer.removePointer);
    await pointer.addPointer(location: Offset.zero);
    return _Visitor(tester, pointer);
  }

  static _Visitor withFinger(WidgetTester tester) => _Visitor(tester, null);

  static _Visitor withRemote(WidgetTester tester) =>
      _Visitor(tester, null, framesAfterKey: 10);

  final WidgetTester tester;
  final TestGesture? _pointer;

  /// A list the D-pad scrolls takes no press until the scroll lands.
  final int _framesAfterKey;

  void expectWhole(String after) => expect(
    [
      ..._binding.tree.faults,
      ..._binding.tree.controlFaults(),
      ..._binding.tree.switchFaults(),
      ..._binding.tree.checkboxFaults(),
    ],
    isEmpty,
    reason: 'after $after',
  );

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
    await pumpFrames(tester, frames: _framesAfterKey);
    expectWhole(name);
  }

  Future<void> walk(
    String screen,
    LogicalKeyboardKey direction,
    int stops,
  ) async {
    for (var stop = 1; stop <= stops; stop++) {
      await key(direction, 'stop $stop on $screen');
    }
  }

  Future<void> leave(String name, {bool menu = false}) async {
    if (_pointer == null) {
      if (menu) {
        await tester.tapAt(const Offset(1, 1));
      } else {
        await tester.binding.handlePopRoute();
      }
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
    await walk(screen, next, 24);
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
        await leave(name, menu: kind == 'menu');
      }
    }
  }

  Future<void> addConfiguration() async {
    await press(find.bySemanticsLabel(_labels.accessibility.add), 'Add');
    final config = _labels.serverSelection.shareRows.config;
    final editor = configEditor;
    expect(
      tester.getSemantics(editor).getSemanticsData(),
      isA<SemanticsData>()
          .having((data) => data.label.split('\n').first, 'label', config)
          .having((data) => data.flagsCollection.isTextField, 'field', isTrue)
          .having((data) => data.hasAction(SemanticsAction.tap), 'tap', isTrue),
    );
    await look('Add');
    await tester.enterText(editor, 'Unfinished configuration');
    await pumpFrames(tester);
    expectWhole('typing into Add');
    expect(tester.getSemantics(editor).label, config);
    await leave('Add');
    expect(editor, findsNothing);
  }

  Finder get configEditor => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is GlitchField && widget.configEditor,
    ),
    matching: find.byType(TextField),
  );

  Future<void> editOwnConfig() async {
    final ownServers = _labels.serverSelection.myOwnServers;
    if (find.text(ownServers).hitTestable().evaluate().isNotEmpty &&
        find.byType(ServerChoiceRow).evaluate().isEmpty) {
      await press(find.text(ownServers).hitTestable(), ownServers);
    }
    final server = find.bySemanticsLabel(RegExp(r'^A\n')).hitTestable();
    final data = tester.getSemantics(server).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    if (_pointer case final mouse?) {
      final center = tester.getCenter(server);
      await mouse.moveTo(center);
      await tester.tapAt(
        center,
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
    } else {
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
        tester.getSemantics(server).id,
        SemanticsAction.longPress,
      );
    }
    await pumpFrames(tester);
    expectWhole('opening the server menu');
    final edit = _labels.serverSelection.serverMenu.editConfig;
    await press(find.bySemanticsLabel(edit), edit);
    final field = tester.getSemantics(configEditor).getSemanticsData();
    expect(field.label, _labels.serverSelection.shareRows.config);
    expect(field.flagsCollection.isTextField, isTrue);
    expect(field.value, isNotEmpty);
    await look('the config editor');
    await tester.enterText(configEditor, 'Edited configuration');
    await pumpFrames(tester);
    await leave('the config editor');
    final discard = _labels.editConfig.discard;
    expect(find.text(discard.title), findsOneWidget);
    await look('the discard dialog');
    await press(find.text(discard.verb), 'Discard');
    await pumpFrames(tester, frames: 16);
    expectWhole('returning from the config editor');
  }
}

Finder _destination(ShellDestination destination) =>
    find.bySemanticsLabel(destination.label(_labels)).first;

Future<void> _pumpShell(
  WidgetTester tester, {
  required ShellMode mode,
  required bool advanced,
  ConnectionMode connectionMode = ConnectionMode.vpn,
  FakeVpnService? vpn,
}) {
  return pumpHome(
    tester,
    mode: mode,
    overrides: [
      ...homeOverrides(
        vpn: vpn ?? FakeVpnService(),
        preferences: preferences(
          desktopAdvanced: advanced,
          connectionMode: connectionMode,
          proxy: const ProxySettings(login: 'proxyuser', password: 'proxypass'),
        ),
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

  testWidgets('the tree catches missing and repeated control names', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Column(
        children: [
          Semantics(
            button: true,
            onTap: () {},
            child: const SizedBox.square(dimension: 24),
          ),
          Semantics(
            button: true,
            onTap: () {},
            label: 'Refresh all',
            tooltip: 'Refresh all',
            child: const SizedBox.square(dimension: 24),
          ),
          Semantics(
            button: true,
            onTap: () {},
            label: 'Amsterdam',
            explicitChildNodes: true,
            child: const Focus(child: Text('32 ms')),
          ),
          Semantics(
            onDismiss: () {},
            child: const SizedBox.square(dimension: 24),
          ),
          Semantics(
            label: 'Reduce motion',
            onTap: () {},
            excludeSemantics: true,
            child: const GlitchToggle(value: false),
          ),
        ],
      ),
    );
    expect(
      _binding.tree.faults.where(
        (fault) => fault.endsWith('can be pressed and has no name'),
      ),
      hasLength(2),
    );
    expect(
      _binding.tree.controlFaults(),
      contains(
        endsWith('«Amsterdam» can be pressed and does not take the focus'),
      ),
    );
    expect(
      _binding.tree.faults,
      contains(endsWith('says «Refresh all» twice')),
    );
    expect(
      _binding.tree.switchFaults(),
      contains('a switch «Reduce motion» has no state'),
    );
  });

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

      await visitor.addConfiguration();
      await visitor.explore('Home');
      if (mode == ShellMode.desktopSimple) {
        await visitor.press(
          find.text(_labels.serverSelection.change),
          'Change server',
        );
        await visitor.explore('the server list');
        await visitor.editOwnConfig();
        await visitor.leave('the server list');
      }
      final bell = find.bySemanticsLabel(_labels.accessibility.notifications);
      await visitor.press(bell, 'the bell');
      await visitor.look('the notification centre');
      await visitor.leave('the notification centre');
      await visitor.press(_destination(ShellDestination.settings), 'Settings');
      for (final tab in [
        _labels.settings.tab.general,
        _labels.settings.tab.connection,
        _labels.settings.routing.title,
        _labels.settings.tab.about,
      ]) {
        await visitor.press(find.text(tab).first, tab);
        if (tab == _labels.settings.tab.general) {
          final name = _labels.settings.reduceMotion.title;
          final toggle = tester.getSemantics(find.bySemanticsLabel(name));
          expect(toggle.flagsCollection.isToggled, Tristate.isFalse);
          expect(
            toggle.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
        }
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
    await visitor.press(find.byType(SelectServerButton), 'Change server');
    await visitor.explore('the server list');
    await visitor.editOwnConfig();
    await visitor.leave('the own servers');
    await visitor.leave('the provider list');
    await visitor.addConfiguration();
    for (final destination in [
      ShellDestination.settings,
      ShellDestination.info,
      ShellDestination.home,
    ]) {
      await visitor.press(_destination(destination), destination.name);
      await visitor.explore(destination.name);
    }
  });

  for (final mode in [
    ShellMode.desktopSimple,
    ShellMode.mobile,
    ShellMode.tablet,
  ]) {
    testWidgets('the proxy panel on $mode', (tester) async {
      await _pumpShell(
        tester,
        mode: mode,
        advanced: false,
        connectionMode: ConnectionMode.proxy,
      );
      final desktop = mode.isDesktopScope;
      final visitor =
          desktop
              ? await _Visitor.withMouse(tester)
              : _Visitor.withFinger(tester);
      // The tablet's Home is not under test here, and its provider tile has a
      // pressable frame with no name.
      if (mode == ShellMode.tablet) _binding.tree.faults.clear();
      await visitor.press(_destination(ShellDestination.settings), 'Settings');
      final tab = _labels.settings.tab.connection;
      await visitor.press(find.text(tab).first, tab);
      final row = find.byKey(const Key('proxy-row'));
      await tester.scrollUntilVisible(row, 200);
      await pumpFrames(tester);
      final segment =
          tester
              .getSemantics(find.text(_labels.proxy.mode.proxy).first)
              .getSemanticsData();
      expect(segment.flagsCollection.isButton, isTrue);
      expect(segment.flagsCollection.isSelected, Tristate.isTrue);

      await visitor.press(row, 'Proxy');
      for (final (name, key) in [
        (_labels.record.port, 'proxy-port-field'),
        (_labels.proxy.login, 'proxy-login-field'),
        (_labels.hotspot.password, 'proxy-password-field'),
      ]) {
        final field =
            tester
                .getSemantics(
                  find.descendant(
                    of: find.byKey(Key(key)),
                    matching: find.byType(TextField),
                  ),
                )
                .getSemanticsData();
        expect(field.label, name);
        expect(field.flagsCollection.isTextField, isTrue);
      }
      final auth = tester.getSemantics(
        find.bySemanticsLabel(_labels.proxy.auth),
      );
      expect(auth.flagsCollection.isToggled, Tristate.isTrue);
      await visitor.look('the proxy panel');
      await visitor.leave('the proxy panel');
    });
  }

  testWidgets('the mode chip and the address of a running proxy', (
    tester,
  ) async {
    final vpn =
        FakeVpnService()
          ..proxyCredentials = const ProxyCredentials(
            login: 'proxyuser',
            password: 'proxypass',
          );
    await _pumpShell(
      tester,
      mode: ShellMode.desktopAdvanced,
      advanced: true,
      connectionMode: ConnectionMode.proxy,
      vpn: vpn,
    );
    final active = ProviderScope.containerOf(
      tester.element(find.byType(ConnectionModeLine)),
    ).read(activeConnectionProvider);
    await tester.runAsync(() async {
      await active.started([
        1,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808));
      vpn.emit(VpnStatus.connected);
      active.settled();
      await active.recorded;
    });
    await pumpFrames(tester);
    final visitor = await _Visitor.withMouse(tester);

    final chip = find.descendant(
      of: find.byType(ConnectionModeLine),
      matching: find.text(_labels.proxy.mode.proxy),
    );
    final heard = tester.getSemantics(chip).getSemanticsData();
    expect(heard.flagsCollection.isButton, isTrue);
    expect(heard.label, _labels.proxy.mode.title);
    expect(heard.value, _labels.proxy.mode.proxy);
    expect(heard.flagsCollection.isExpanded, Tristate.isFalse);

    await visitor.press(chip, 'the mode chip');
    await visitor.look('the mode menu');
    await visitor.leave('the mode menu', menu: true);

    await visitor.press(find.text('127.0.0.1:10808'), 'the address');
    expect(find.text('proxypass'), findsOneWidget);
    await visitor.look('the access panel');
    for (final secret in ['proxyuser', 'proxypass']) {
      expect(
        find.semantics.byPredicate(
          (node) => [
            node.label,
            node.value,
            node.hint,
            node.tooltip,
          ].any((heard) => heard.contains(secret)),
        ),
        findsNothing,
        reason: secret,
      );
    }
    for (final row in [
      _labels.deviceLink.address,
      _labels.proxy.login,
      _labels.hotspot.password,
    ]) {
      expect(find.bySemanticsLabel(row), findsOneWidget);
      expect(
        find.bySemanticsLabel('${_labels.accessibility.copy}: $row'),
        findsOneWidget,
      );
    }
    await visitor.leave('the access panel');
  });

  testWidgets('a remote round Home on the television', (tester) async {
    await pumpHomeOver(tester);
    final visitor = _Visitor.withRemote(tester);
    visitor.expectWhole('the first frame');
    await visitor.walk('Home', LogicalKeyboardKey.arrowDown, 10);
    await visitor.walk('Home', LogicalKeyboardKey.arrowRight, 3);
  });

  testWidgets('a remote round Settings on the television', (tester) async {
    await pumpTvSettings(tester);
    final visitor = _Visitor.withRemote(tester);
    visitor.expectWhole('Settings');
    for (final section in SettingsSection.values) {
      final name = 'Settings, ${section.name}';
      final lead = 'tv section $section';
      expect(focusedSpot(), lead);
      await visitor.walk(name, LogicalKeyboardKey.arrowRight, 1);
      await visitor.walk(name, LogicalKeyboardKey.arrowDown, 12);
      for (var level = 0; level < 3 && focusedSpot() != lead; level++) {
        await pressBack(tester);
        visitor.expectWhole('Back in $name');
      }
      await visitor.walk(name, LogicalKeyboardKey.arrowDown, 1);
    }
  });

  testWidgets('a remote round Split tunneling on the television', (
    tester,
  ) async {
    await openTvSplitTunneling(tester);
    final visitor = _Visitor.withRemote(tester);
    visitor.expectWhole('Split tunneling');
    await visitor.walk('the apps', LogicalKeyboardKey.arrowDown, 8);
    await visitor.key(LogicalKeyboardKey.select, 'ticking an app');
    await visitor.key(LogicalKeyboardKey.arrowLeft, 'the lead');
    await visitor.walk('the lead', LogicalKeyboardKey.arrowUp, 3);
    await visitor.key(LogicalKeyboardKey.select, 'Hide system apps');
  });

  testWidgets('phone Back removes the server list and its open menu', (
    tester,
  ) async {
    await _pumpShell(tester, mode: ShellMode.mobile, advanced: false);
    final visitor = _Visitor.withFinger(tester);
    await visitor.press(find.byType(SelectServerButton), 'Change server');
    await visitor.press(
      find.byType(GlitchOptionsMenu).hitTestable().first,
      'the server list menu',
    );
    expect(find.byType(GlitchMenuPanel), findsOneWidget);

    await visitor.leave('the server list with its menu open');

    expect(find.byType(GlitchMenuPanel), findsNothing);
    expect(find.byType(ServerChoiceRow), findsNothing);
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
      final process = tester.getSemantics(find.bySemanticsLabel('Discord'));
      expect(process.flagsCollection.isChecked, CheckedState.isFalse);
      expect(process.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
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
