// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/ui/glitch_dialog_card.dart';
import 'package:glitch/core/ui/keyboard_forcer.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/remote_controls.dart';
import 'package:glitch/core/ui/tv_typing_overlay.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late _FakeWatcher watcher;
  var keyboardShows = 0;

  bool? written;

  Future<void> pumpOverlay(
    WidgetTester tester, {
    String text = '',
    RemoteTypingCommit? commit,
    bool tickersEnabled = false,
  }) async {
    written = null;
    keyboardShows = 0;
    watcher = _FakeWatcher();
    await pumpScreen(
      tester,
      Builder(
        builder:
            (context) => TextButton(
              onPressed:
                  () async =>
                      written = await showTvTypingOverlay(
                        context,
                        label: 'Field',
                        initialText: text,
                        commit: commit ?? (_) => const RemoteTypingWritten(),
                      ),
              child: const Text('open'),
            ),
      ),
      mode: ShellMode.television,
      overrides: [
        keyboardForcerProvider.overrideWithValue(() async {
          keyboardShows++;
        }),
        keyboardWatcherProvider.overrideWithValue(watcher),
      ],
      // The overlay's field keeps a caret blinking, which never settles.
      settle: false,
      tickersEnabled: tickersEnabled,
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester, frames: 3);
  }

  testWidgets('a screen reader hears what the field is', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOverlay(tester, text: 'typed');

    final field = tester.getSemantics(find.byType(EditableText));
    expect(field.label, 'Field');
    expect(field.value, 'typed');
    handle.dispose();
  });

  // Design: TV20.
  testWidgets('a long link entered whole shows its end, where the caret is', (
    tester,
  ) async {
    await pumpOverlay(tester, tickersEnabled: true);
    await tester.enterText(find.byType(EditableText), 'a' * 2000);
    await pumpFrames(tester, frames: 20);

    final position =
        tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .controller!
            .position;
    expect(position.maxScrollExtent, greaterThan(0));
    final editable =
        tester
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
    final caret = editable.getLocalRectForCaret(editable.selection!.extent);
    final panel = tester.getRect(find.byType(SingleChildScrollView));
    expect(editable.localToGlobal(caret.topLeft).dy, greaterThan(panel.top));
    expect(
      editable.localToGlobal(caret.bottomLeft).dy,
      lessThanOrEqualTo(panel.bottom),
    );
  });

  testWidgets('the system hiding the keyboard shows Cancel and Save', (
    tester,
  ) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await pumpFrames(tester, frames: 2);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.resetViewInsets();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(find.text(_labels.common.save), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });

  testWidgets('the host telling the keyboard is hidden shows Cancel and Save '
      'though no inset ever moved', (tester) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    watcher.hostSaysHidden();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });

  group('with the keyboard hidden by the host', () {
    Future<void> hideKeyboard(WidgetTester tester) async {
      await pumpOverlay(tester);
      watcher.hostSaysHidden();
      await pumpFrames(tester, frames: 2);
    }

    Future<void> focusField(WidgetTester tester) async {
      tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .requestFocus();
      await pumpFrames(tester, frames: 2);
    }

    testWidgets('the field gaining the focus leaves the keyboard down', (
      tester,
    ) async {
      await hideKeyboard(tester);
      final shows = keyboardShows;

      await focusField(tester);

      expect(keyboardShows, shows);
      expect(find.text(_labels.common.save), findsOneWidget);
    });

    // The fake forcer counts only the overlay's forced shows; the field's own
    // unforced request appears only in the text input's log.
    testWidgets('the field gaining the focus asks the system for no keyboard', (
      tester,
    ) async {
      await hideKeyboard(tester);
      tester.testTextInput.log.clear();

      await focusField(tester);

      expect(
        tester.testTextInput.log.map((call) => call.method),
        isNot(contains('TextInput.show')),
      );
    });

    testWidgets('OK on the field brings the keyboard back', (tester) async {
      await hideKeyboard(tester);
      await focusField(tester);
      final shows = keyboardShows;

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await pumpFrames(tester, frames: 2);

      expect(keyboardShows, shows + 1);
      expect(find.text(_labels.common.save), findsNothing);
    });
  });

  testWidgets('the panel stands its gap above the keyboard', (tester) async {
    await pumpOverlay(tester);

    final panel = find.byType(GlitchDialogCard);
    final scale = tester.element(panel).tokens.metrics.scale;
    final stageHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final keyboardTop = stageHeight * (1 - TvLayout.keyboardShare);

    expect(
      tester.getBottomLeft(panel).dy,
      moreOrLessEquals(keyboardTop - TvLayout.typingKeyboardGap * scale),
    );
  });

  testWidgets(
    'showing Cancel and Save tells the host the keyboard is handled',
    (tester) async {
      await pumpOverlay(tester);
      expect(watcher.handled, 0);

      watcher.hostSaysHidden();
      await pumpFrames(tester, frames: 2);

      expect(watcher.handled, 1);
    },
  );

  group('a route over the overlay', () {
    Future<void> coverOverlay(WidgetTester tester) async {
      Navigator.of(tester.element(find.byType(GlitchDialogCard))).push(
        MaterialPageRoute<void>(
          builder:
              (_) => const Material(
                child: Center(
                  child: TextButton(onPressed: null, child: Text('over')),
                ),
              ),
        ),
      );
      await pumpFrames(tester, frames: 3);
    }

    testWidgets('tells the host the keyboard is handled, so its Back is not '
        'taken', (tester) async {
      await pumpOverlay(tester);

      await coverOverlay(tester);

      expect(watcher.handled, 1);
    });

    testWidgets('is not answered by a keyboard hide the host reports', (
      tester,
    ) async {
      await pumpOverlay(tester);
      await coverOverlay(tester);

      watcher.hostSaysHidden();
      await pumpFrames(tester, frames: 2);

      expect(find.text(_labels.common.save), findsNothing);
    });

    testWidgets('asks for the keyboard again once it is current', (
      tester,
    ) async {
      await pumpOverlay(tester);
      final shows = keyboardShows;
      await coverOverlay(tester);

      Navigator.of(tester.element(find.text('over'))).pop();
      await pumpFrames(tester, frames: 3);

      expect(keyboardShows, greaterThan(shows));
    });

    testWidgets('a keyboard that has already gone shows Cancel and Save '
        'without asking for it again', (tester) async {
      await pumpOverlay(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpFrames(tester, frames: 2);
      await coverOverlay(tester);
      tester.view.resetViewInsets();
      await pumpFrames(tester, frames: 2);
      final shows = keyboardShows;

      Navigator.of(tester.element(find.text('over'))).pop();
      await pumpFrames(tester, frames: 3);

      expect(find.text(_labels.common.save), findsOneWidget);
      expect(keyboardShows, shows);
    });
  });

  testWidgets('closing the overlay stops watching the keyboard', (
    tester,
  ) async {
    await pumpOverlay(tester);
    expect(watcher.listening, 1);

    await pressKeyboardDone(tester);

    expect(find.text('Field'), findsNothing);
    expect(watcher.listening, 0);
  });

  group('a link longer than the panel can hold', () {
    final longText = List.filled(60, 'vless://example.net:443?a=b').join('&');

    testWidgets(
      'grows upward to the safe area, then scrolls inside the field',
      (tester) async {
        await pumpOverlay(tester, text: longText);

        final panel = find.byType(GlitchDialogCard);
        expect(
          tester.getTopLeft(panel).dy,
          moreOrLessEquals(TvLayout.safeVertical),
        );
        final scrollable = tester.state<ScrollableState>(
          find.descendant(of: panel, matching: find.byType(Scrollable)).first,
        );
        expect(scrollable.position.maxScrollExtent, greaterThan(0));
      },
    );

    testWidgets(
      'leaves the ring whole: no clip comes closer to the field than the ring',
      (tester) async {
        await pumpOverlay(tester, text: longText);

        // The scroll's own overscroll indicator clips around the field: it
        // leaves the ring its room, as the clip of a scrolling column does.
        final field = tester.getRect(find.byType(TextField));
        final clips = find.descendant(
          of: find.byType(GlitchDialogCard),
          matching: find.ancestor(
            of: find.byType(TextField),
            matching: find.byType(ClipRect),
          ),
        );
        for (final clip in clips.evaluate()) {
          final rect = tester.getRect(find.byWidget(clip.widget));
          expect(rect.left, lessThanOrEqualTo(field.left - TvLayout.focusRoom));
          expect(
            rect.right,
            greaterThanOrEqualTo(field.right + TvLayout.focusRoom),
          );
          expect(rect.top, lessThanOrEqualTo(field.top - TvLayout.focusRoom));
        }
      },
    );
  });

  testWidgets('the panel holds the message line before a message comes', (
    tester,
  ) async {
    await pumpOverlay(
      tester,
      commit: (_) => const RemoteTypingRefused('Not a thing'),
    );
    final before = tester.getSize(find.byType(GlitchDialogCard)).height;

    await pressKeyboardDone(tester);

    expect(find.text('Not a thing'), findsOneWidget);
    expect(tester.getSize(find.byType(GlitchDialogCard)).height, before);
  });

  group('what a field answers to the text', () {
    testWidgets('written closes the overlay and answers true', (tester) async {
      await pumpOverlay(tester, commit: (_) => const RemoteTypingWritten());

      await pressKeyboardDone(tester);

      expect(find.text('Field'), findsNothing);
      expect(written, isTrue);
    });

    testWidgets('left alone closes it and answers false', (tester) async {
      await pumpOverlay(tester, commit: (_) => const RemoteTypingLeftAlone());

      await pressKeyboardDone(tester);

      expect(find.text('Field'), findsNothing);
      expect(written, isFalse);
    });

    testWidgets('refused keeps it open with the message', (tester) async {
      await pumpOverlay(
        tester,
        commit: (_) => const RemoteTypingRefused('Not a thing'),
      );

      await pressKeyboardDone(tester);

      expect(find.text('Not a thing'), findsOneWidget);
      expect(find.text('Field'), findsOneWidget);
      expect(written, isNull);
    });
  });
}

/// A host that says nothing until a test has it say the keyboard is hidden.
class _FakeWatcher extends KeyboardWatcher {
  final _listeners = <VoidCallback>[];
  var handled = 0;

  int get listening => _listeners.length;

  void hostSaysHidden() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  @override
  VoidCallback listen(VoidCallback onHidden) {
    _listeners.add(onHidden);
    return () => _listeners.remove(onHidden);
  }

  @override
  void keyboardHandled() => handled++;
}
