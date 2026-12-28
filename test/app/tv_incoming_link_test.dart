// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/core/ui/tv_screen.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/config_file_picker.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/tv/tv_add_config.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/inspector_host.dart' show reduceMotion;
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// Outside links open the TV confirmation. A link can enter over an idle TV18
// but cannot interrupt a transfer, typing, file picking or an active add.

final _t = AppLocale.en.translations;
final _labels = _t.addConfig;
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=tcp&security=none#Amsterdam%201';
final _serverLink = 'glitch://import/${base64Text(_vless)}';
final _serverListLink = 'glitch://import/${base64Text(tvReceivedServers)}';
final _subscriptionLink =
    'glitch://import/${base64Text('https://sub.example.invalid/api/token123')}';
const _typedServer =
    'vless://11111111-2222-3333-4444-555555555555@a.example.net:443#Mine';
const _typed = 'https://sub.example.net/api/v1/client/subscribe?token=ab12';

/// A file dialog that has not returned until a test completes [result].
class _PendingFilePicker implements ConfigFilePicker {
  final result = Completer<PickedTextFile>();

  @override
  Future<PickedTextFile> pick() => result.future;

  @override
  Future<bool> canPick() async => true;
}

final app = OsLinkApp();

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

Future<int> _storedServerCount(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await pumpFrames(tester);
  final stored = await tester.runAsync(
    () => app.database.select(app.database.servers).get(),
  );
  return stored!.length;
}

/// What names the control the D-pad stands on: its label, else the text or
/// the semantic label it shows.
String _stop() {
  final focus = FocusManager.instance.primaryFocus!;
  if (focus.debugLabel != null) return focus.debugLabel!;
  String? text;
  void visit(Element element) {
    if (text != null) return;
    final widget = element.widget;
    if (widget is Text && widget.data != null) {
      text = widget.data;
      return;
    }
    if (widget is Semantics && (widget.properties.label ?? '').isNotEmpty) {
      text = widget.properties.label;
      return;
    }
    element.visitChildren(visit);
  }

  focus.context!.visitChildElements(visit);
  if (text == null) {
    focus.context!.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Semantics && (widget.properties.label ?? '').isNotEmpty) {
        text = widget.properties.label;
        return false;
      }
      return element.widget is! TvScreen;
    });
  }
  return text ?? '<unnamed>';
}

void _tvTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) => underAndroid(() => body(tester)));
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> passGuard(WidgetTester tester) async {
    await tester.pump(
      GlitchContainerMotion.externalInputGuard + const Duration(seconds: 1),
    );
    await pumpFrames(tester);
  }

  _tvTest('with no flow open opens TV21 on the link, holding Add until '
      'the guard has passed', (tester) async {
    await app.pump(tester, ShellMode.television);

    await app.deliver(tester, _serverLink);

    expect(find.byType(TvScreen), findsOneWidget);
    final flow = openAddConfigOf(tester).flow!;
    expect(flow.confirming, isNotNull);
    expect(find.text(_labels.submit), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await pumpFrames(tester);
    expect(flow.confirming, isNotNull);
    expect(await _storedServerCount(tester), 0);

    await passGuard(tester);
    expect(_focused(), _labels.submit);
  });

  _tvTest('a link that does not read raises its toast, which stays with '
      'animations disabled', (tester) async {
    reduceMotion(tester);
    await app.pump(tester, ShellMode.television);

    await app.deliver(tester, 'glitch://import/bm90YWxpbms');
    // The countdown restarts after the first frame, which starts its clock.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_t.configImport.malformedLink), findsOneWidget);
    expect(find.byType(TvScreen), findsNothing);
  });

  _tvTest('an outside server list opens TV155 without exposing its text', (
    tester,
  ) async {
    await app.pump(tester, ShellMode.television);
    await app.deliver(tester, _serverListLink);

    final flow = openAddConfigOf(tester).flow!;
    expect(flow.step, AddConfigStep.linkConfirm);
    expect(flow.input.text, isEmpty);
    expect(find.text('7 SERVERS'), findsOneWidget);
    expect(find.text('Frankfurt 1'), findsOneWidget);

    await passGuard(tester);
    expect(_focused(), _labels.submit);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.select,
    ]);
    expect(find.text(_labels.exit.title), findsOneWidget);
    expect(await _storedServerCount(tester), 0);
  });

  Future<void> openTvAddFlow(
    WidgetTester tester, {
    ConfigFilePicker? picker,
    PickedTextFile picked = const NothingPicked(),
  }) async {
    await app.pump(
      tester,
      ShellMode.television,
      overrides: [
        configFilePickerProvider.overrideWithValue(
          picker ?? FakeConfigFilePicker(picked),
        ),
        pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      ],
    );
    final shell = tester.element(find.byType(HomeShell));
    unawaited(pushTvAddConfig(shell, shell as WidgetRef));
    await pumpFrames(tester);
  }

  int screens() => find.byType(TvScreen, skipOffstage: false).evaluate().length;

  _tvTest('over TV18, with nothing typed, goes on to TV21 on the link', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    final flow = openAddConfigOf(tester).flow!;
    expect(find.text(_labels.tvTypeLink), findsOneWidget);

    await app.deliver(tester, _serverLink);

    expect(openAddConfigOf(tester).flow, same(flow));
    expect(flow.confirming, isNotNull);
    expect(find.text(_labels.tvTypeLink), findsNothing);
    expect(find.text(_labels.submit), findsOneWidget);

    await passGuard(tester);
    expect(_focused(), _labels.submit);
  });

  _tvTest(
    'an outside server list reuses the open TV18 flow and waits for Add',
    (tester) async {
      await openTvAddFlow(tester);
      final flow = openAddConfigOf(tester).flow!;
      expect(find.text(_labels.tvTypeLink), findsOneWidget);

      await app.deliver(tester, _serverListLink);

      expect(openAddConfigOf(tester).flow, same(flow));
      expect(flow.step, AddConfigStep.linkConfirm);
      expect(flow.input.text, isEmpty);
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('7 SERVERS'), findsOneWidget);

      await passGuard(tester);
      expect(_focused(), _labels.submit);
      expect(await _storedServerCount(tester), 0);

      await pressKeys(tester, [LogicalKeyboardKey.select]);

      expect(await _storedServerCount(tester), 7);
      expect(openAddConfigOf(tester).flow, isNull);
    },
  );

  _tvTest('over TV21 on a typed subscription, a flow in use, leaves the '
      'text', (tester) async {
    await openTvAddFlow(tester);
    await openTypeLink(tester);
    await enterLink(tester, _typed);
    await pressKeyboardDone(tester);
    final flow = openAddConfigOf(tester).flow!;
    expect(flow.input.text, _typed);
    expect(flow.isInUse, isTrue);

    await app.deliver(tester, _serverLink);

    expect(openAddConfigOf(tester).flow, same(flow));
    expect(flow.confirming, isNull);
    expect(flow.input.text, _typed);
  });

  _tvTest('over TV21 on a typed single server leaves the server', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    await openTypeLink(tester);
    await enterLink(tester, _typedServer);
    await pressKeyboardDone(tester);
    final flow = openAddConfigOf(tester).flow!;
    expect(flow.step, AddConfigStep.rawConfig);

    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  _tvTest('during the typing overlay, leaves what is typed there', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    await openTypeLink(tester);
    await enterLink(tester, _typedServer);
    final flow = openAddConfigOf(tester).flow!;

    await app.deliver(tester, _serverLink);
    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);

    // Back answers the toast first, and the field has the keyboard again.
    expect(linkQuestion, findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpFrames(tester);
    expect(linkQuestion, findsNothing);
    await pressKeyboardDone(tester);
    await passGuard(tester);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  _tvTest('during the typing overlay, leaves no hold when it is closed '
      'and the next import shows the file', (tester) async {
    await openTvAddFlow(tester, picked: const PickedText(_typedServer));
    await openTypeLink(tester);
    final flow = openAddConfigOf(tester).flow!;

    await app.deliver(tester, _serverLink);
    for (var back = 0; back < 2; back++) {
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
    }
    await tester.tap(find.text(AppLocale.en.translations.common.cancel));
    await pumpFrames(tester);

    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);

    await pressKeys(tester, [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.select,
    ]);
    await tester.pump(const Duration(seconds: 1));
    await pumpFrames(tester);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  _tvTest('during TV19 is left out', (tester) async {
    await openTvAddFlow(tester);
    await openReceive(tester);
    final flow = openAddConfigOf(tester).flow!;
    final shownBefore = screens();

    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);
    expect(screens(), shownBefore);
  });

  _tvTest('while a file is being picked is left out, and taken once the '
      'dialog has closed', (tester) async {
    final picker = _PendingFilePicker();
    await openTvAddFlow(tester, picker: picker);
    final flow = openAddConfigOf(tester).flow!;
    await openImportFromFile(tester);
    final shownBefore = screens();

    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);
    expect(screens(), shownBefore);

    picker.result.complete(const NothingPicked());
    await pumpFrames(tester);
    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNotNull);
    await passGuard(tester);
  });

  group('a link from outside is walked by the arrows', () {
    Future<List<String>> stopsDownFromAdd(WidgetTester tester) async {
      await passGuard(tester);
      final stops = <String>[_stop()];
      for (var press = 0; press < 4; press++) {
        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        stops.add(_stop());
      }
      return stops;
    }

    _tvTest('TV86, a server: Add, then Server alone, with no fingerprint', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.television);
      await app.deliver(tester, _serverLink);

      expect(await stopsDownFromAdd(tester), [
        _labels.submit,
        _t.linkConfirm.section.server,
        _t.linkConfirm.section.server,
        _t.linkConfirm.section.server,
        _t.linkConfirm.section.server,
      ]);
      expect(find.text(_t.subscriptionDetails.fromSettings), findsNothing);
      expect(
        find.text(_t.subscriptionDetails.section.connection),
        findsNothing,
      );
    });

    _tvTest('TV85, a subscription: Add alone, with no show or copy', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.television);
      await app.deliver(tester, _subscriptionLink);

      expect(await stopsDownFromAdd(tester), everyElement(_labels.submit));
      expect(find.bySemanticsLabel(_t.accessibility.showAddress), findsNothing);
      expect(find.bySemanticsLabel(_t.accessibility.copy), findsNothing);
    });

    for (final (name, link) in [
      ('TV85', _subscriptionLink),
      ('TV86', _serverLink),
    ]) {
      _tvTest('$name: ← from Add is the way back and → returns to Add', (
        tester,
      ) async {
        await app.pump(tester, ShellMode.television);
        await app.deliver(tester, link);
        await passGuard(tester);

        await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
        expect(_stop(), tvScreenBackLabel);
        await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
        expect(_stop(), _labels.submit);
      });
    }
  });
}
