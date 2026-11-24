// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/receive_from_tv/receive_from_tv_flow.dart';
import 'package:glitch_vpn/app/receive_from_tv/receive_from_tv_panel.dart';
import 'package:glitch_vpn/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/link_form.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/vpn/received_document.dart'
    show maximumReportServers;
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_run_step.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/copy_button.dart';
import '../support/diagnostics_run.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_peer_name.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_receiving_link.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.translations.deviceLink;
final _all = AppLocale.en.translations;

const _logs =
    '2026-11-13T09:30:05.000Z info core: started\n'
    '2026-11-13T09:30:06.000Z error xray: handshake failed';
const _connections =
    '2026-11-13T09:30:05.000Z opened xray tcp example.org:443 (socks) '
    '-> <server> [Proxy]';

void main() {
  setUpAll(loadAppFonts);

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group('$mode', () {
      late FakeReportFiles files;

      Future<void> open(
        WidgetTester tester,
        FakeLinkOpener<ReceivingLink> opener,
      ) async {
        files = FakeReportFiles();
        final host = await pumpPanelHost(
          tester,
          mode: mode,
          overrides: [
            receivingLinkOpenerProvider.overrideWithValue(opener.opener),
            reportFilesProvider.overrideWithValue(files),
            qrScannerProvider.overrideWithValue(
              FakeQrScanner([const ScannerReady()]),
            ),
          ],
        );
        unawaited(showReceiveFromTv(host.context));
        await tester.pumpAndSettle();
      }

      Future<void> typeAddressAndCode(
        WidgetTester tester, {
        String address = '192.168.1.24:41873',
        String code = 'K7Q-M2X',
      }) async {
        await tester.enterText(find.byType(TextField).at(0), address);
        await tester.enterText(find.byType(TextField).at(1), code);
        await tester.pump();
      }

      // Pumped by hand: a button's loader never settles.
      Future<void> connect(WidgetTester tester) async {
        await tester.tap(find.text(_labels.connect));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      // The payload is read on a worker isolate, which needs a real loop.
      Future<void> letItArrive(WidgetTester tester) async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)),
        );
        await tester.pumpAndSettle();
      }

      Future<void> receive(
        WidgetTester tester,
        LinkDocumentKind kind,
        String text,
      ) async {
        await open(
          tester,
          FakeLinkOpener.receiving(Ok(FakeReceivingLink.text(kind, text))),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);
      }

      Future<void> pop(WidgetTester tester) async {
        unawaited(
          tester.state<NavigatorState>(find.byType(Navigator).first).maybePop(),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('opens on the address and the code', (tester) async {
        await open(tester, FakeLinkOpener.receiving());

        expect(find.text(_labels.receiveFromTv), findsOneWidget);
        expect(find.text(_labels.address), findsOneWidget);
        expect(find.text(_labels.code), findsOneWidget);
        expect(
          tester
              .widget<GlitchButton>(
                find.ancestor(
                  of: find.text(_labels.connect),
                  matching: find.byType(GlitchButton),
                ),
              )
              .onPressed,
          isNull,
        );
      });

      testWidgets('opens on empty fields with the focus in Address, and '
          'only the phone offers the scanner', (tester) async {
        await open(tester, FakeLinkOpener.receiving());

        final fields = tester.widgetList<TextField>(find.byType(TextField));
        expect(fields.map((field) => field.controller!.text), ['', '']);
        expect(fields.first.focusNode?.hasFocus, isTrue);
        expect(
          find.text(_all.scanner.title),
          mode.hasCamera ? findsOneWidget : findsNothing,
        );
      });

      Future<void> expectOnField(
        WidgetTester tester, {
        required Result<ReceivingLink, LinkFailure> answer,
        required LinkFormField field,
        required String message,
      }) async {
        await open(tester, FakeLinkOpener.receiving(answer));
        await typeAddressAndCode(tester);
        await connect(tester);

        GlitchField fieldOf(LinkFormField which) => tester.widget<GlitchField>(
          find.descendant(
            of:
                find
                    .ancestor(
                      of: find.text(switch (which) {
                        LinkFormField.address => _labels.address,
                        LinkFormField.code => _labels.code,
                      }),
                      matching: find.byType(Column),
                    )
                    .first,
            matching: find.byType(GlitchField),
          ),
        );
        expect(fieldOf(field).message, message);
        expect(fieldOf(field).tone, GlitchFieldTone.error);
        expect(
          fieldOf(
            LinkFormField.values.singleWhere((one) => one != field),
          ).message,
          isNull,
        );
        expect(
          tester
              .widget<TextField>(find.byType(TextField).at(0))
              .controller!
              .text,
          '192.168.1.24:41873',
        );
      }

      testWidgets('a wrong code lands on Code with the tries left', (
        tester,
      ) async {
        await expectOnField(
          tester,
          answer: const Err(LinkWrongCode(triesLeft: 2)),
          field: LinkFormField.code,
          message: _all.deviceLink.wrongCode(n: 2),
        );
      });

      testWidgets('an expired code lands on Code', (tester) async {
        await expectOnField(
          tester,
          answer: const Err(LinkCodeExpired()),
          field: LinkFormField.code,
          message: _labels.codeExpiredHint,
        );
      });

      testWidgets('a TV not reached lands on Address', (tester) async {
        await expectOnField(
          tester,
          answer: const Err(LinkPeerNotReached()),
          field: LinkFormField.address,
          message: _labels.tvNotReached,
        );
        expect(find.text(_labels.sameNetwork), findsOneWidget);
      });

      testWidgets('the link is asked for what was typed', (tester) async {
        final opener = FakeLinkOpener.receiving();
        await open(tester, opener);
        await typeAddressAndCode(tester, code: 'k7q m2x');
        await connect(tester);

        expect(opener.opened.single.host, '192.168.1.24');
        expect(opener.opened.single.port, 41873);
        expect(opener.opened.single.code, 'K7QM2X');
      });

      testWidgets('shows the TV while it sends, its name isolated', (
        tester,
      ) async {
        final link = FakeReceivingLink(peerName: 'Living room');
        await open(tester, FakeLinkOpener.receiving(Ok(link)));
        await typeAddressAndCode(tester);
        await connect(tester);

        expect(link.received, 1);
        expect(
          find.text(
            _all.deviceLink.receivingFrom(name: isolatedName('Living room')),
          ),
          findsOneWidget,
        );
      });

      testWidgets(
        'a TV that sent no name reads TV, with its host once (DM11)',
        (tester) async {
          await open(
            tester,
            FakeLinkOpener.receiving(Ok(FakeReceivingLink(peerName: ''))),
          );
          await typeAddressAndCode(tester);
          await connect(tester);

          expect(
            find.text(
              _all.deviceLink.receivingFrom(
                name: isolatedName(_all.deviceLink.tvName),
              ),
            ),
            findsOneWidget,
          );
          expect(find.text('192.168.1.24'), findsOneWidget);
          expect(find.textContaining('41873'), findsNothing);
        },
      );

      testWidgets('a report opens as the diagnostics report from the TV', (
        tester,
      ) async {
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(
              FakeReceivingLink.of(
                LinkDocumentKind.report,
                sampleReport(sampleMixedRun()).bytes,
              ),
            ),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        expect(find.text(_all.diagnostics.reportTitle), findsOneWidget);
        expect(
          find.text(_labels.from(name: isolatedName(defaultPeerName))),
          findsOneWidget,
        );
        expect(find.text(_all.common.save), findsOneWidget);
        expect(find.text(_all.serverSelection.share), findsOneWidget);
        expect(find.text(_all.diagnostics.openProviderSupport), findsNothing);
      });

      testWidgets('a report of a thousand servers builds the rows in view', (
        tester,
      ) async {
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(
              FakeReceivingLink.of(
                LinkDocumentKind.report,
                sampleReport(sampleRun(count: maximumReportServers)).bytes,
              ),
            ),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        expect(find.byType(DiagnosticServerRow), findsWidgets);
        expect(
          find.byType(DiagnosticServerRow).evaluate().length,
          lessThan(40),
        );
      });

      testWidgets('logs open as Logs with Copy and Share and no Hide', (
        tester,
      ) async {
        await receive(tester, LinkDocumentKind.logs, _logs);

        expect(find.text(_all.logs.title), findsOneWidget);
        expect(find.text(_all.shareSheet.copy), findsOneWidget);
        expect(find.text(_all.serverSelection.share), findsOneWidget);
        expect(find.text(_all.shareSheet.hideAppNames), findsNothing);
        expect(find.textContaining('xray: handshake failed'), findsOneWidget);
        expect(
          find.text(_labels.from(name: isolatedName(defaultPeerName))),
          findsOneWidget,
        );
      });

      testWidgets('connections open as Connections', (tester) async {
        await receive(tester, LinkDocumentKind.connections, _connections);

        expect(find.text(_all.inspector.connections), findsOneWidget);
        expect(find.text(_all.shareSheet.hideAppNames), findsNothing);
      });

      testWidgets('copying takes exactly what arrived', (tester) async {
        final copied = <String?>[];
        captureClipboard(copied.add);
        await receive(tester, LinkDocumentKind.logs, _logs);

        await tester.tap(find.text(_all.shareSheet.copy));
        await tester.pump();

        expect(copied, [_logs]);
      });

      testWidgets('what is not a TV payload returns to the form', (
        tester,
      ) async {
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(FakeReceivingLink(payload: utf8.encode('hello there').asBytes)),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        expect(find.text(_labels.unreadableData), findsOneWidget);
        expect(find.text(_labels.pressNewCode), findsOneWidget);
        expect(find.text(_labels.connect), findsOneWidget);
      });

      testWidgets('a line too long to draw returns to the form', (
        tester,
      ) async {
        await receive(tester, LinkDocumentKind.logs, 'a' * 200000);

        expect(find.text(_labels.unreadableData), findsOneWidget);
        expect(find.text(_labels.connect), findsOneWidget);
      });

      testWidgets('a payload over what the link carries says so', (
        tester,
      ) async {
        final link = FakeReceivingLink();
        await open(tester, FakeLinkOpener.receiving(Ok(link)));
        await typeAddressAndCode(tester);
        await connect(tester);

        link.deliver(const Err(LinkPayloadTooLarge()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(_labels.tooLarge), findsOneWidget);
        expect(find.text(_labels.tvNotReached), findsNothing);
      });

      testWidgets('nothing is written before Save, Copy or Share', (
        tester,
      ) async {
        final copied = <String?>[];
        captureClipboard(copied.add);
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(
              FakeReceivingLink.of(
                LinkDocumentKind.report,
                sampleReport(sampleRun()).bytes,
              ),
            ),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        expect(files.saved, isEmpty);
        expect(files.shared, isEmpty);
        expect(copied, isEmpty);
      });

      testWidgets('closing an unsaved report asks to discard it', (
        tester,
      ) async {
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(
              FakeReceivingLink.of(
                LinkDocumentKind.report,
                sampleReport(sampleRun()).bytes,
              ),
            ),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        await pop(tester);

        expect(find.text(_all.diagnostics.discard.title), findsOneWidget);
        expect(find.text(_all.diagnostics.reportTitle), findsOneWidget);

        await tester.tap(find.text(_all.common.cancel));
        await tester.pumpAndSettle();
        expect(find.text(_all.diagnostics.reportTitle), findsOneWidget);

        await pop(tester);
        await tester.tap(find.text(_all.diagnostics.discard.verb));
        await tester.pumpAndSettle();
        expect(find.text(_all.diagnostics.reportTitle), findsNothing);
      });

      testWidgets('a saved report closes without asking', (tester) async {
        await open(
          tester,
          FakeLinkOpener.receiving(
            Ok(
              FakeReceivingLink.of(
                LinkDocumentKind.report,
                sampleReport(sampleRun()).bytes,
              ),
            ),
          ),
        );
        await typeAddressAndCode(tester);
        await connect(tester);
        await letItArrive(tester);

        await tester.tap(find.text(_all.common.save));
        await tester.pumpAndSettle();
        expect(files.saved, hasLength(1));

        await pop(tester);

        expect(find.text(_all.diagnostics.discard.title), findsNothing);
        expect(find.text(_all.diagnostics.reportTitle), findsNothing);
      });

      testWidgets('logs close without asking', (tester) async {
        await receive(tester, LinkDocumentKind.logs, _logs);

        await pop(tester);

        expect(find.text(_all.diagnostics.discard.title), findsNothing);
        expect(find.text(_all.logs.title), findsNothing);
      });

      testWidgets('leaving while the TV sends closes the link', (tester) async {
        final link = FakeReceivingLink();
        await open(tester, FakeLinkOpener.receiving(Ok(link)));
        await typeAddressAndCode(tester);
        await connect(tester);
        expect(link.closed, isFalse);

        await pop(tester);
        // The loader never settles; the sheet goes in its own time.
        await tester.pump(const Duration(milliseconds: 600));

        expect(link.closed, isTrue);
      });

      testWidgets('closing the form leaves no controller used after disposal', (
        tester,
      ) async {
        await open(tester, FakeLinkOpener.receiving());
        await typeAddressAndCode(tester);

        unawaited(
          tester.state<NavigatorState>(find.byType(Navigator).first).maybePop(),
        );
        // Frames while the sheet or the drawer still animates out.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(TextField), findsNothing);
      });

      testWidgets('a link that fails while the TV sends returns to the form', (
        tester,
      ) async {
        final link = FakeReceivingLink();
        await open(tester, FakeLinkOpener.receiving(Ok(link)));
        await typeAddressAndCode(tester);
        await connect(tester);

        link.deliver(const Err(LinkCodeExpired()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(_labels.connectionLost), findsOneWidget);
        expect(find.text(_labels.connect), findsOneWidget);
      });
    });
  }

  test('a link that opens after the flow was left is closed', () async {
    final opening = Completer<Result<ReceivingLink, LinkFailure>>();
    final link = FakeReceivingLink();
    final flow = ReceiveFromTvFlow(
      open:
          ({required address, required port, required code}) => opening.future,
    );
    flow.form.address.text = '192.168.1.24:41873';
    flow.form.code.text = 'K7Q-M2X';
    final connecting = flow.connect();

    await flow.leave();
    opening.complete(Ok(link));
    await connecting;
    await Future<void>.delayed(Duration.zero);

    expect(link.closed, isTrue);
    expect(link.received, 0);
    flow.dispose();
  });

  group('the failure a link ends with', () {
    Future<LinkFormFailure?> endedBy(
      Result<Uint8List, LinkFailure> answer,
    ) async {
      final flow = ReceiveFromTvFlow(
        open:
            FakeLinkOpener.receiving(
              Ok(FakeReceivingLink(answer: answer)),
            ).opener,
      );
      addTearDown(flow.dispose);
      flow.form.address.text = '192.168.1.24:41873';
      flow.form.code.text = 'K7QM2X';
      await flow.connect();
      return flow.form.failure;
    }

    testWidgets('a payload over the ceiling is its own failure', (
      tester,
    ) async {
      expect(
        await endedBy(const Err(LinkPayloadTooLarge())),
        isA<PayloadTooLargeFailure>(),
      );
    });

    testWidgets("a payload that is not a TV's is its own failure", (
      tester,
    ) async {
      expect(
        await endedBy(Ok(Uint8List.fromList(utf8.encode('hello there')))),
        isA<UnreadablePayloadFailure>(),
      );
    });

    testWidgets('a link that ends under the transfer is a cut link', (
      tester,
    ) async {
      expect(
        await endedBy(const Err(LinkCodeExpired())),
        isA<LinkCutFailure>(),
      );
      expect(await endedBy(const Err(LinkClosed())), isA<LinkCutFailure>());
    });
  });
}

extension on List<int> {
  Uint8List get asBytes => Uint8List.fromList(this);
}
