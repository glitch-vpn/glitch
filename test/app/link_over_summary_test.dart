// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/tv_screen.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/config_file_picker.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/tv/tv_add_config.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

final _t = AppLocale.en.translations;
final _labels = _t.addConfig;

String _import(String text) => 'glitch://import/${base64Text(text)}';

const _firstUrl = 'https://first.example.invalid/api/token123';
const _secondUrl = 'https://second.example.invalid/api/token456';
const _secondAddress = 'https://second.example.invalid/********';
final _first = _import(_firstUrl);
final _second = _import(_secondUrl);
final _server = _import(
  'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
  '?type=tcp&security=none#Amsterdam%201',
);
final _servers = _import(tvReceivedServers);
final _routing =
    'glitch://routing/add/${base64Text(jsonEncode({
      'proxy': ['example.org'],
    }))}';

/// Answers a deletion when the test does.
class _DeletingController extends RecordingAddController {
  _DeletingController(this._deletion);

  final Future<Result<void, RepositoryFailure>> _deletion;

  @override
  Future<Result<void, RepositoryFailure>> deleteProvider(int providerId) =>
      _deletion;
}

/// The app updates the subscription that has just been added.
class _UpdatingTheAdded extends FetchingSubscriptions {
  @override
  Set<int> build() => const {7};
}

const _panelShells = [ShellMode.mobile, ShellMode.desktopSimple];
const _everyShell = [..._panelShells, ShellMode.television];

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  setUp(() {
    RecordingAddController.stored.clear();
    RecordingAddController.subscribed.clear();
    RecordingAddController.deleted.clear();
  });

  AddConfigFlow? flowOf(WidgetTester tester) => openAddConfigOf(tester).flow;

  Future<void> pump(
    WidgetTester tester,
    ShellMode mode, {
    bool updatesTheAdded = false,
    Completer<Result<void, RepositoryFailure>>? deletion,
  }) => app.pump(
    tester,
    mode,
    overrides: [
      homeControllerProvider.overrideWith(
        () =>
            deletion == null
                ? RecordingAddController()
                : _DeletingController(deletion.future),
      ),
      pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      configFilePickerProvider.overrideWithValue(
        FakeConfigFilePicker(const PickedText(_firstUrl)),
      ),
      if (updatesTheAdded)
        fetchingSubscriptionsProvider.overrideWith(_UpdatingTheAdded.new),
    ],
  );

  /// Runs out the hold over what a link opened.
  Future<void> settle(WidgetTester tester) async {
    await pumpPastLinkHold(tester);
    await pumpFrames(tester);
  }

  Future<void> deliver(WidgetTester tester, String link) async {
    await app.deliver(tester, link);
    await settle(tester);
  }

  /// Delivers [link] and stops before the frame that draws what it opened.
  Future<void> deliverWithoutFrame(WidgetTester tester, String link) async {
    app.source.controller.add(link);
    await tester.idle();
  }

  Future<void> pressAdd(WidgetTester tester, ShellMode mode) async {
    RecordingAddController.firstFetch = Completer();
    if (mode.isTelevision) {
      await pressKeys(tester, [LogicalKeyboardKey.select]);
    } else {
      await tester.tap(find.text(_labels.submit));
    }
    await pumpFrames(tester);
  }

  /// Adds what the open stepper holds, up to its summary.
  Future<void> addShown(WidgetTester tester, ShellMode mode) async {
    await pressAdd(tester, mode);
    landFirstFetch();
    await pumpFrames(tester);
    expect(flowOf(tester)!.step, AddConfigStep.added);
  }

  Future<void> openSummary(WidgetTester tester, ShellMode mode) async {
    await pump(tester, mode);
    await deliver(tester, _first);
    await addShown(tester, mode);
  }

  void expectSecondConfirmed(WidgetTester tester) {
    expect(find.text(_secondAddress), findsOneWidget);
    expect(find.text(_labels.addedTitle), findsNothing);
    expect(flowOf(tester)!.step, AddConfigStep.linkConfirm);
    expect(RecordingAddController.subscribed, [_firstUrl]);
    expect(RecordingAddController.stored, isEmpty);
    expect(RecordingAddController.deleted, isEmpty);
  }

  void modeTest(
    String name,
    List<ShellMode> modes,
    Future<void> Function(WidgetTester tester, ShellMode mode) body,
  ) {
    for (final mode in modes) {
      testWidgets('$name (${mode.name})', (tester) async {
        if (!mode.isTelevision) return body(tester, mode);
        await underAndroid(() => body(tester, mode));
      });
    }
  }

  testWidgets('the desktop plus opens a fresh stepper over the summary', (
    tester,
  ) async {
    await openSummary(tester, ShellMode.desktopSimple);
    final summary = flowOf(tester)!;
    final held = await tester.startGesture(
      tester.getCenter(find.text(_labels.done)),
    );
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await tester.pump();
    expect(flowOf(tester)?.inputHeld, isTrue);
    await settle(tester);
    await held.up();
    await pumpFrames(tester);

    expect(flowOf(tester)?.step, AddConfigStep.empty);
    expect(flowOf(tester)?.inputHeld, isFalse);
    expect(summary.isDisposed, isTrue);
    expect(RecordingAddController.subscribed, [_firstUrl]);
  });

  group('a link over «Subscription added»', () {
    modeTest(
      'opens the confirmation of a second subscription in a stepper of '
      'its own',
      _everyShell,
      (tester, mode) async {
        await openSummary(tester, mode);
        final summary = flowOf(tester);

        await deliver(tester, _second);

        expectSecondConfirmed(tester);
        expect(flowOf(tester), isNot(same(summary)));
        expect(summary!.isDisposed, isTrue);

        await addShown(tester, mode);
        expect(RecordingAddController.subscribed, [_firstUrl, _secondUrl]);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester);
        expect(find.text(_labels.addedTitle), findsNothing);
        expect(flowOf(tester), isNull);
      },
    );

    modeTest('that was reached by hand opens too', _everyShell, (
      tester,
      mode,
    ) async {
      await pump(tester, mode);
      final shell = tester.element(find.byType(HomeShell));
      if (mode.isTelevision) {
        unawaited(pushTvAddConfig(shell, shell as WidgetRef));
        await pumpFrames(tester);
        await openImportFromFile(tester);
      } else {
        unawaited(showAddConfig(shell, shell as WidgetRef));
        await pumpFrames(tester);
        await tester.enterText(find.byType(EditableText).last, _firstUrl);
      }
      await pumpFrames(tester);
      await addShown(tester, mode);

      await deliver(tester, _second);

      expectSecondConfirmed(tester);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      expect(flowOf(tester), isNull);
      expect(find.byType(TvScreen), findsNothing);
    });

    modeTest(
      'whose subscription is being updated opens and leaves it stored',
      _everyShell,
      (tester, mode) async {
        await pump(tester, mode, updatesTheAdded: true);
        await deliver(tester, _first);
        await addShown(tester, mode);

        await deliver(tester, _second);

        expectSecondConfirmed(tester);
      },
    );

    modeTest('that landed and is not drawn yet asks nothing', _everyShell, (
      tester,
      mode,
    ) async {
      await pump(tester, mode);
      await deliver(tester, _first);
      await pressAdd(tester, mode);
      landFirstFetch();
      await tester.idle();
      expect(find.text(_labels.addedTitle), findsNothing);
      expect(flowOf(tester)!.step, AddConfigStep.added);

      await deliver(tester, _second);

      expect(find.text(_labels.exit.verb), findsNothing);
      expectSecondConfirmed(tester);
    });

    modeTest('opens a server and several servers', _everyShell, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      await deliver(tester, _server);
      expect(find.text('Amsterdam 1'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      await deliver(tester, _first);
      await addShown(tester, mode);
      await deliver(tester, _servers);
      expect(find.text(_labels.addedTitle), findsNothing);
      expect(
        flowOf(tester)!.step,
        mode.isTelevision ? AddConfigStep.linkConfirm : AddConfigStep.rawConfig,
      );
      expect(RecordingAddController.stored, isEmpty);
    });

    modeTest('gives way to a routing profile', _everyShell, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      await deliver(tester, _routing);
      expect(find.text(_labels.addedTitle), findsNothing);
      expect(find.text(_t.routingImport.title), findsOneWidget);
    });

    for (final link in [toListenerLink, fromListenerLink]) {
      modeTest('gives way to $link', _panelShells, (tester, mode) async {
        await openSummary(tester, mode);
        await deliver(tester, link);
        expect(find.text(_labels.addedTitle), findsNothing);
        expect(find.text(_t.deviceLink.connect), findsOneWidget);
      });
    }

    modeTest('is left for a device link', const [ShellMode.television], (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      await deliver(tester, toListenerLink);
      expect(find.text(_labels.addedTitle), findsOneWidget);
    });

    modeTest(
      'that Stop is deleting keeps it, and gives way once the '
      'deletion is refused',
      _everyShell,
      (tester, mode) async {
        final deletion = Completer<Result<void, RepositoryFailure>>();
        await pump(tester, mode, deletion: deletion);
        await deliver(tester, _first);
        await pressAdd(tester, mode);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester);
        landFirstFetch();
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.exit.verb));
        await pumpFrames(tester);
        expect(flowOf(tester)!.step, AddConfigStep.added);

        await deliver(tester, _second);
        expect(find.text(_secondAddress), findsNothing);

        deletion.complete(const Err(ProviderMissing(7)));
        await pumpFrames(tester);
        await deliver(tester, _second);
        expectSecondConfirmed(tester);
      },
    );

    modeTest('that Stop deletes closes and opens nothing', _everyShell, (
      tester,
      mode,
    ) async {
      final deletion = Completer<Result<void, RepositoryFailure>>();
      await pump(tester, mode, deletion: deletion);
      await deliver(tester, _first);
      await pressAdd(tester, mode);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      landFirstFetch();
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.exit.verb));
      await pumpFrames(tester);
      await deliver(tester, _second);

      deletion.complete(const Ok(null));
      await settle(tester);

      expect(flowOf(tester), isNull);
      expect(find.text(_labels.addedTitle), findsNothing);
    });
  });

  modeTest(
    'a question over the summary keeps it and the link opens nothing',
    _everyShell,
    (tester, mode) async {
      await pump(tester, mode);
      await deliver(tester, _first);
      await pressAdd(tester, mode);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      landFirstFetch();
      await pumpFrames(tester);

      for (final link in [_second, _routing]) {
        await deliver(tester, link);
        expect(find.text(_labels.exit.verb), findsOneWidget);
        expect(find.text(_secondAddress), findsNothing);
        expect(find.text(_t.routingImport.title), findsNothing);
      }

      await tester.tap(find.text(_labels.exit.verb));
      await settle(tester);
      expect(RecordingAddController.deleted, hasLength(1));
      expect(flowOf(tester), isNull);
    },
  );

  group('a press on Done of the summary a link closes adds nothing:', () {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      modeTest('${kind.name} held across the arrival', _panelShells, (
        tester,
        mode,
      ) async {
        await openSummary(tester, mode);
        final done = tester.getCenter(find.text(_labels.done));
        final held = await tester.startGesture(done, kind: kind);
        await tester.pump(const Duration(milliseconds: 50));

        await deliver(tester, _second);
        await held.up();
        await pumpFrames(tester);

        expectSecondConfirmed(tester);
      });

      modeTest('${kind.name} let go before the link is drawn', _panelShells, (
        tester,
        mode,
      ) async {
        await openSummary(tester, mode);
        final done = tester.getCenter(find.text(_labels.done));
        final held = await tester.startGesture(done, kind: kind);
        await tester.pump(const Duration(milliseconds: 50));

        await deliverWithoutFrame(tester, _second);
        await held.up();
        await settle(tester);

        expectSecondConfirmed(tester);
      });

      for (final (moment, outlastsHold) in [
        ('let go at once', false),
        ('held on', true),
      ]) {
        modeTest(
          '${kind.name} in the frame of the arrival, $moment',
          _panelShells,
          (tester, mode) async {
            await openSummary(tester, mode);
            final summary = flowOf(tester);
            final done = tester.getCenter(find.text(_labels.done));

            await deliverWithoutFrame(tester, _second);
            expect(flowOf(tester), isNot(same(summary)));
            expect(find.text(_labels.done), findsOneWidget);
            final press = await tester.startGesture(done, kind: kind);
            if (outlastsHold) await settle(tester);
            await press.up();
            await settle(tester);

            expectSecondConfirmed(tester);
          },
        );
      }
    }

    LogicalKeyboardKey keyOf(ShellMode mode) =>
        mode.isTelevision
            ? LogicalKeyboardKey.select
            : LogicalKeyboardKey.enter;

    Future<void> focusDone(WidgetTester tester) async {
      Focus.of(tester.element(find.text(_labels.done))).requestFocus();
      await tester.pump();
    }

    /// Repeats the held key until the hold over what arrived has ended, then
    /// runs [check] after each of several repeats more: an even number of them
    /// would undo what an odd one does.
    Future<void> repeatThroughHold(
      WidgetTester tester,
      ShellMode mode,
      VoidCallback check,
    ) async {
      Future<void> repeat() async {
        await tester.sendKeyRepeatEvent(keyOf(mode));
        await tester.pump(const Duration(milliseconds: 30));
      }

      final deadline = tester.binding.clock.fromNowBy(
        const Duration(seconds: 10),
      );
      while (flowOf(tester)!.inputHeld) {
        expect(tester.binding.clock.now().isBefore(deadline), isTrue);
        await repeat();
      }
      await pumpFrames(tester);
      for (var repeats = 0; repeats < 5; repeats++) {
        await repeat();
        check();
      }
    }

    modeTest('a key held across the arrival', _everyShell, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      // Done acts on the key's way down, so off the television, where it has
      // the focus from the start, the key goes down beside it.
      await tester.sendKeyDownEvent(keyOf(mode));
      if (!mode.isTelevision) await focusDone(tester);

      await deliverWithoutFrame(tester, _second);
      await repeatThroughHold(
        tester,
        mode,
        () => expectSecondConfirmed(tester),
      );
      await tester.sendKeyUpEvent(keyOf(mode));
      await settle(tester);

      expectSecondConfirmed(tester);
    });

    modeTest(
      'a key held across the arrival, and pressed anew it acts',
      _panelShells,
      (tester, mode) async {
        await openSummary(tester, mode);
        await tester.sendKeyDownEvent(keyOf(mode));
        await focusDone(tester);
        await deliverWithoutFrame(tester, _second);
        await repeatThroughHold(tester, mode, () {});
        await tester.sendKeyUpEvent(keyOf(mode));

        await tester.sendKeyEvent(keyOf(mode));
        await tester.pump();

        expect(find.text(_secondUrl), findsOneWidget);
      },
    );

    modeTest('a key held as a server arrives', _panelShells, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      await tester.sendKeyDownEvent(keyOf(mode));
      await focusDone(tester);

      await deliverWithoutFrame(tester, _server);
      await repeatThroughHold(tester, mode, () {
        expect(find.text('Amsterdam 1'), findsOneWidget);
        expect(find.text('firefox'), findsNothing);
        expect(RecordingAddController.stored, isEmpty);
      });
      await tester.sendKeyUpEvent(keyOf(mode));
    });

    modeTest('a finger or a key held as several servers arrive', _panelShells, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      final held = await tester.startGesture(
        tester.getCenter(find.text(_labels.done)),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await deliverWithoutFrame(tester, _servers);
      await repeatThroughHold(tester, mode, () {
        expect(flowOf(tester)!.step, AddConfigStep.rawConfig);
        expect(RecordingAddController.stored, isEmpty);
      });
      await held.up();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await settle(tester);

      expect(flowOf(tester)!.step, AddConfigStep.rawConfig);
      expect(RecordingAddController.stored, isEmpty);
    });

    modeTest('a key in the frame of the arrival', _everyShell, (
      tester,
      mode,
    ) async {
      await openSummary(tester, mode);
      await focusDone(tester);

      await deliverWithoutFrame(tester, _second);
      await tester.sendKeyDownEvent(keyOf(mode));
      await repeatThroughHold(
        tester,
        mode,
        () => expectSecondConfirmed(tester),
      );
      await tester.sendKeyUpEvent(keyOf(mode));
      await settle(tester);

      expectSecondConfirmed(tester);
    });

    modeTest('a screen reader\'s tap on the button that was', _everyShell, (
      tester,
      mode,
    ) async {
      final semantics = tester.ensureSemantics();
      await openSummary(tester, mode);
      final node = tester.getSemantics(find.text(_labels.done));
      final owner = node.owner!;
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      void tapOldNode() => owner.performAction(node.id, SemanticsAction.tap);

      await deliverWithoutFrame(tester, _second);
      tapOldNode();
      await tester.pump();
      tapOldNode();
      await settle(tester);
      tapOldNode();
      await settle(tester);

      expectSecondConfirmed(tester);
      semantics.dispose();
    });
  });
}
