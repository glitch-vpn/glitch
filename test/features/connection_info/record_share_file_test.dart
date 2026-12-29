// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/connection_info/application/inspector_controller.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch/features/connection_info/application/record_share_file.dart';
import 'package:glitch/features/connection_info/presentation/record_share.dart';
import 'package:glitch/core/utils/share_cache.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/launcher_identity.dart';
import '../../support/pump_screen.dart';

Future<Directory> _unusedCacheDirectory() =>
    throw StateError('Unexpected share');

void main() {
  setUpAll(loadAppFonts);
  setUp(() => answerLauncherIdentity(disguised: false));

  test('keeps the newest whole lines that fit, oldest first', () {
    expect(
      newestWholeLines(['aaaa', 'bbbb', 'cccc'], byteLimit: 9),
      'bbbb\ncccc',
    );
    expect(newestWholeLines(['aaaa', 'bbbb'], byteLimit: 4), 'bbbb');
    expect(newestWholeLines(['abcd'], byteLimit: 3), isEmpty);
    expect(
      newestWholeLines(['aaaa', 'bbbb', 'cccc'], byteLimit: 100),
      'aaaa\nbbbb\ncccc',
    );
    // 'é' is two bytes, so the limit is not a count of Dart characters.
    expect(newestWholeLines(['éééé', 'aaaa'], byteLimit: 4), 'aaaa');
  });

  test('a blank tail is not text, and Copy needs the newest line to fit', () {
    final tooLong = 'x' * (clipboardCopyByteLimit + 1);
    expect(
      newestWholeLines([tooLong, '', ''], byteLimit: clipboardCopyByteLimit),
      isEmpty,
    );
    expect(newestLineFitsClipboard([tooLong, '']), isFalse);
    expect(newestLineFitsClipboard(['short', tooLong]), isFalse);
    expect(newestLineFitsClipboard([tooLong, 'short']), isTrue);
    expect(newestLineFitsClipboard(const ['', '']), isFalse);
    // A trailing empty line's separator leaves the line one byte short.
    final atLimit = 'a' * clipboardCopyByteLimit;
    expect(newestLineFitsClipboard([atLimit]), isTrue);
    expect(newestLineFitsClipboard([atLimit, '']), isFalse);
    expect(
      newestWholeLines([atLimit, ''], byteLimit: clipboardCopyByteLimit),
      isEmpty,
    );
    // 30000 code units sits between one and three bytes each.
    expect(newestLineFitsClipboard(['a' * 30000]), isTrue);
    expect(newestLineFitsClipboard(['文' * 30000]), isFalse);
  });

  test('names a log file with a UTC timestamp', () {
    expect(
      recordShareFileName(
        logsShareFilePrefix,
        DateTime.utc(2026, 12, 7, 17, 11),
      ),
      'glitch-logs-20261207T171100Z.txt',
    );
  });

  test('joins a full buffer off the calling isolate', () async {
    final lines = [
      for (var index = 0; index < VpnService.logCapacity; index++) _body(index),
    ];
    final caller = Isolate.current.debugName;
    final seen = await runOffUiThread(
      () => (debugName: Isolate.current.debugName, text: lines.join('\n')),
    );

    expect(seen.debugName, isNot(caller));
    expect(seen.text.split('\n'), lines);
    expect(utf8.encode(seen.text).length, greaterThan(clipboardCopyByteLimit));
  });

  test('share and copy of a full buffer leave the caller', () async {
    final lines = _formattedBuffer();
    final cache = Directory.systemTemp.createTempSync('record_share_off');
    addTearDown(() => cache.deleteSync(recursive: true));
    var left = 0;
    final target = RecordShareTarget(
      cacheDirectory: () async => cache,
      shareSheet:
          (params) async => const ShareResult('', ShareResultStatus.success),
      offUiThread: <T>(computation) async {
        left++;
        return await computation();
      },
    );

    await target.share(filePrefix: logsShareFilePrefix, lines: lines);
    expect(left, 1);

    captureClipboard((text) {});
    await target.copy(lines);
    expect(left, 2);
  });

  test('copy of many short non-latin lines leaves the caller', () async {
    final lines = [
      for (var index = 0; index < VpnService.logCapacity; index++) '文' * 30,
    ];
    var characters = 0;
    for (final line in lines) {
      characters += line.length + 1;
    }
    expect(characters, lessThanOrEqualTo(clipboardCopyByteLimit));
    expect(
      utf8.encode(lines.join('\n')).length,
      greaterThan(clipboardCopyByteLimit),
    );

    captureClipboard((text) {});
    var left = false;
    await RecordShareTarget(
      cacheDirectory: _unusedCacheDirectory,
      offUiThread: <T>(computation) async {
        left = true;
        return await computation();
      },
    ).copy(lines);

    expect(left, isTrue);
  });

  test('copy of a short list stays on the caller', () async {
    final copied = <String>[];
    captureClipboard((text) => copied.add(text!));
    var left = false;
    await RecordShareTarget(
      cacheDirectory: _unusedCacheDirectory,
      offUiThread: <T>(computation) async {
        left = true;
        return await computation();
      },
    ).copy(const ['one', 'two']);

    expect(left, isFalse);
    expect(copied, ['one\ntwo']);
  });

  test('copy of a full buffer hands the clipboard the newest lines', () async {
    final lines = _formattedBuffer();
    final copied = <String>[];
    captureClipboard((text) => copied.add(text!));

    await RecordShareTarget(cacheDirectory: _unusedCacheDirectory).copy(lines);

    _expectMaximalSuffix(copied.single, lines);
  });

  test('share writes every line of a full buffer into the file', () async {
    final cache = Directory.systemTemp.createTempSync('record_share_file');
    addTearDown(() => cache.deleteSync(recursive: true));
    final lines = _formattedBuffer();
    XFile? handed;
    final wrote = await RecordShareTarget(
      cacheDirectory: () async => cache,
      shareSheet: (params) async {
        handed = params.files!.single;
        return const ShareResult('', ShareResultStatus.success);
      },
      clock: () => DateTime.utc(2026, 12, 7, 17, 11),
    ).share(filePrefix: logsShareFilePrefix, lines: lines);

    expect(wrote, isTrue);
    final file = handed!;
    expect(file.mimeType, textPlainMimeType);
    expect(p.basename(file.path), 'glitch-logs-20261207T171100Z.txt');
    expect(p.dirname(file.path), p.join(cache.path, recordsShareFolder));
    expect(File(file.path).readAsStringSync(), lines.join('\n'));
  });

  test('a second share leaves the file the first is handing over', () async {
    final cache = Directory.systemTemp.createTempSync('record_share_overlap');
    addTearDown(() => cache.deleteSync(recursive: true));
    final opened = Completer<String>();
    final release = Completer<void>();
    var sheets = 0;
    final target = RecordShareTarget(
      cacheDirectory: () async => cache,
      shareSheet: (params) async {
        sheets++;
        opened.complete(params.files!.single.path);
        await release.future;
        return const ShareResult('', ShareResultStatus.success);
      },
      clock: () => DateTime.utc(2026, 12, 7, 17, 11),
      offUiThread: <T>(computation) async => computation(),
    );

    final first = target.share(
      filePrefix: logsShareFilePrefix,
      lines: const ['one'],
    );
    final path = await opened.future;
    final second = await target.share(
      filePrefix: logsShareFilePrefix,
      lines: const ['two'],
    );

    expect(second, isFalse);
    expect(sheets, 1);
    expect(File(path).readAsStringSync(), 'one');
    release.complete();
    expect(await first, isTrue);
    expect(File(path).readAsStringSync(), 'one');
  });

  testWidgets('Logs share a full redacted buffer and copy its newest lines', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    for (var index = 0; index < VpnService.logCapacity; index++) {
      vpn.loggedLines.add(
        VpnLog(
          at: DateTime.utc(2026, 12, 7, 17, 11, index % 60),
          level: VpnLogLevel.info,
          component: 'mihomo',
          message: _body(index),
        ),
      );
    }
    final cache = Directory.systemTemp.createTempSync('record_share_logs');
    addTearDown(() => cache.deleteSync(recursive: true));
    final copied = <String>[];
    final handed = <XFile>[];
    captureClipboard((text) => copied.add(text!));

    await _pumpOpener(
      tester,
      cache: cache,
      handed: handed,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      keep: (ref) => ref.watch(logsControllerProvider),
      open:
          (context, ref) => showRecordShare(
            context,
            linesFor:
                ref.read(logsControllerProvider.notifier).shareLinesLoader(),
            filePrefix: logsShareFilePrefix,
          ),
    );

    final lines = ProviderScope.containerOf(
      tester.element(find.text('Open')),
    ).read(logsControllerProvider.notifier).shareLines(hideAppNames: false);
    expect(lines, hasLength(VpnService.logCapacity));
    expect(lines.first.length, inInclusiveRange(150, 250));
    expect(lines.join('\n'), isNot(contains('203.0.113')));
    expect(lines.first, contains('<ip>'));

    await tester.tap(find.text('Open'));
    await pumpFrames(tester);
    expect(find.textContaining('#${VpnService.logCapacity - 1}'), findsNothing);
    expect(find.textContaining('#0'), findsWidgets);

    await _press(tester, find.widgetWithText(GlitchButton, 'Share'));
    expect(File(handed.single.path).readAsStringSync(), lines.join('\n'));

    await _press(tester, find.widgetWithText(GlitchButton, 'Copy'));
    _expectMaximalSuffix(copied.single, lines);
  });

  testWidgets(
    'the Routing Inspector shares every route and copies the newest',
    (tester) async {
      final vpn = FakeVpnService();
      final cache = Directory.systemTemp.createTempSync('record_share_routes');
      addTearDown(() => cache.deleteSync(recursive: true));
      final copied = <String>[];
      final handed = <XFile>[];
      captureClipboard((text) => copied.add(text!));

      await _pumpOpener(
        tester,
        cache: cache,
        handed: handed,
        overrides: inspectorOverrides(vpn),
        keep: (ref) => ref.watch(inspectorControllerProvider),
        open:
            (context, ref) => showRecordShare(
              context,
              linesFor:
                  ref
                      .read(inspectorControllerProvider.notifier)
                      .shareLinesLoader(),
              filePrefix: routesShareFilePrefix,
            ),
      );
      await startInspectorRecording(tester);
      for (var index = 0; index < VpnService.logCapacity; index++) {
        vpn.emitConnection(
          connectionEvent(
            millisecond: index % 1000,
            host: 'host-$index.example',
            rule: 'ProcessName(chrome.exe)',
          ),
        );
      }
      await pumpFrames(tester);

      final lines = ProviderScope.containerOf(tester.element(find.text('Open')))
          .read(inspectorControllerProvider.notifier)
          .shareLines(hideAppNames: false);
      expect(lines, hasLength(VpnService.logCapacity));
      expect(lines.last, contains('host-1999.example'));
      expect(lines.last, contains('ProcessName(chrome.exe)'));

      await tester.tap(find.text('Open'));
      await pumpFrames(tester);
      expect(find.textContaining('host-1999.example'), findsNothing);

      await _press(tester, find.widgetWithText(GlitchButton, 'Share'));
      final file = handed.single;
      expect(p.basename(file.path), 'glitch-routes-20261207T171100Z.txt');
      expect(File(file.path).readAsStringSync(), lines.join('\n'));

      await _press(tester, find.widgetWithText(GlitchButton, 'Copy'));
      _expectMaximalSuffix(copied.single, lines);
      expect(copied.single, contains('host-1999.example'));
      expect(copied.single, isNot(contains('host-0.example')));
    },
  );

  testWidgets('Copy is off when the newest line does not fit', (tester) async {
    final cache = Directory.systemTemp.createTempSync('record_share_huge');
    addTearDown(() => cache.deleteSync(recursive: true));
    final tooLong = 'x' * (clipboardCopyByteLimit + 1);

    await _pumpOpener(
      tester,
      cache: cache,
      handed: [],
      overrides: const [],
      keep: (_) {},
      open:
          (context, ref) => showRecordShare(
            context,
            linesFor: ({required hideAppNames}) async => [tooLong, ''],
            filePrefix: logsShareFilePrefix,
          ),
    );
    await tester.tap(find.text('Open'));
    await pumpFrames(tester);

    expect(
      tester
          .widget<GlitchButton>(find.widgetWithText(GlitchButton, 'Copy'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<GlitchButton>(find.widgetWithText(GlitchButton, 'Share'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('the sheet redacts visible lines on open and hidden on toggle', (
    tester,
  ) async {
    final cache = Directory.systemTemp.createTempSync('record_share_once');
    addTearDown(() => cache.deleteSync(recursive: true));
    var calls = 0;

    await _pumpOpener(
      tester,
      cache: cache,
      handed: [],
      overrides: const [],
      keep: (_) {},
      open:
          (context, ref) => showRecordShare(
            context,
            linesFor: ({required hideAppNames}) async {
              calls++;
              return [hideAppNames ? 'hidden name' : 'chrome.exe'];
            },
            filePrefix: logsShareFilePrefix,
          ),
    );
    await tester.tap(find.text('Open'));
    await pumpFrames(tester);

    expect(calls, 1);
    expect(find.textContaining('chrome.exe'), findsWidgets);

    await tester.tap(find.text('Hide app names'));
    await pumpFrames(tester);

    expect(calls, 2);
    expect(find.textContaining('hidden name'), findsWidgets);

    await tester.tap(find.text('Hide app names'));
    await pumpFrames(tester);

    expect(calls, 2);
    expect(find.textContaining('chrome.exe'), findsWidgets);
  });
}

void _expectMaximalSuffix(String text, List<String> lines) {
  expect(text, isNotEmpty);
  expect(utf8.encode(text).length, lessThanOrEqualTo(clipboardCopyByteLimit));
  expect(text.split('\n').last, lines.last);
  expect(lines.join('\n').endsWith(text), isTrue);
  final kept = text.split('\n').length;
  expect(kept, lessThan(lines.length));
  final older = lines[lines.length - kept - 1];
  expect(
    utf8.encode('$older\n$text').length,
    greaterThan(clipboardCopyByteLimit),
  );
}

/// A log message of about 170 characters, with an address the redactor masks.
String _body(int index) {
  final address = '203.0.113.${index % 250}';
  final message =
      'accepted tcp $address from the browser through the selected proxy '
      'after the rule matched #$index';
  return message.padRight(170, '.');
}

List<String> _formattedBuffer() => [
  for (var index = 0; index < VpnService.logCapacity; index++)
    '2026-12-07T17:11:${(index % 60).toString().padLeft(2, '0')}.000Z '
        'info mihomo: ${_body(index)}',
];

/// Runs the button's work on a real event loop: the file write does not
/// finish inside a pumped frame.
Future<void> _press(WidgetTester tester, Finder finder) async {
  final button = tester.widget<GlitchButton>(finder);
  await tester.runAsync(() async {
    button.onPressed!();
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
}

Future<void> _pumpOpener(
  WidgetTester tester, {
  required Directory cache,
  required List<XFile> handed,
  required List<Override> overrides,
  required void Function(WidgetRef ref) keep,
  required void Function(BuildContext context, WidgetRef ref) open,
}) => pumpScreen(
  tester,
  Consumer(
    builder: (context, ref, _) {
      keep(ref);
      return GlitchButton.secondary(
        label: 'Open',
        onPressed: () => open(context, ref),
      );
    },
  ),
  overrides: [
    ...overrides,
    recordShareTargetProvider.overrideWithValue(
      RecordShareTarget(
        cacheDirectory: () async => cache,
        shareSheet: (params) async {
          handed.addAll(params.files ?? const []);
          return const ShareResult('', ShareResultStatus.success);
        },
        clock: () => DateTime.utc(2026, 12, 7, 17, 11),
        offUiThread:
            <T>(FutureOr<T> Function() computation) async =>
                await computation(),
      ),
    ),
  ],
  settle: false,
  tickersEnabled: true,
);
