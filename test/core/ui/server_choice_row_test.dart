// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/badges/protocol_line.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/data/sources/parsed_server.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a pointer row opens its options by a right click', (
    tester,
  ) async {
    var picks = 0;
    await pumpScreen(
      tester,
      Center(
        child: ServerChoiceRow(
          name: 'Alpha',
          protocol: ServerProtocol.vless,
          rawLink: 'vless://alpha',
          serverId: 1,
          pingMilliseconds: 40,
          onTap: () => picks++,
          end: ServerRowEnd.pointer,
          favourite: (on: false, onToggle: () {}),
          onPing: () {},
          menuItems: [GlitchMenuItem(label: 'Rename', onSelected: () {})],
        ),
      ),
      mode: ShellMode.desktopAdvanced,
      tickersEnabled: true,
    );

    final row = tester.getSemantics(find.bySemanticsLabel(RegExp(r'^Alpha\n')));
    expect(row.flagsCollection.isButton, isTrue);
    expect(row.flagsCollection.isFocused, isNot(Tristate.none));
    expect(row.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(find.bySemanticsLabel('Check ping'), findsOneWidget);
    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      row.id,
      SemanticsAction.tap,
    );
    expect(picks, 1);

    expect(find.text('Rename'), findsNothing);

    await tester.tap(find.text('Alpha'), buttons: kSecondaryMouseButton);
    await pumpFrames(tester);

    expect(find.text('Rename'), findsOneWidget);
  });

  testWidgets('a list row carries no certificate mark', (tester) async {
    await pumpScreen(
      tester,
      Center(
        child: ServerChoiceRow(
          name: 'Alpha',
          protocol: ServerProtocol.hysteria2,
          rawLink: 'hysteria2://p@h:443?insecure=1',
          serverId: 1,
          pingMilliseconds: 40,
          onTap: () {},
        ),
      ),
      mode: ShellMode.mobile,
    );

    expect(find.byType(ProtocolLine), findsOneWidget);
    expect(find.byType(TlsUnverifiedMark), findsNothing);
  });

  testWidgets('a short provider line ellipsises the provider and keeps the '
      'protocol whole', (tester) async {
    await pumpScreen(
      tester,
      const Center(
        child: SizedBox(
          width: 192,
          child: ProviderProtocolLine(
            provider: 'A provider with a very long display name indeed',
            protocol: ServerProtocol.vless,
            rawLink: 'vless://id@example.invalid:443?security=reality',
            transport: 'xhttp',
          ),
        ),
      ),
      mode: ShellMode.mobile,
    );

    final provider = tester.renderObject<RenderParagraph>(
      find.text('A provider with a very long display name indeed'),
    );
    expect(provider.didExceedMaxLines, isTrue);
    final protocol = tester.renderObject<RenderParagraph>(
      find.textContaining('vless', findRichText: true),
    );
    expect(protocol.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('a Favourites row shows its protocol beside its provider on '
        '${mode.name}', (tester) async {
      await pumpScreen(
        tester,
        Center(
          child: ServerChoiceRow(
            name: 'Alpha',
            provider: 'Acme VPN',
            protocol: ServerProtocol.vless,
            rawLink: 'vless://alpha',
            transport: 'xhttp',
            serverId: 1,
            pingMilliseconds: 40,
            onTap: () {},
            end:
                mode == ShellMode.mobile
                    ? ServerRowEnd.touch
                    : ServerRowEnd.pointer,
            favourite: (on: true, onToggle: () {}),
            onPing: () {},
          ),
        ),
        mode: mode,
      );

      expect(find.text('Acme VPN'), findsOneWidget);
      expect(find.textContaining('vless', findRichText: true), findsOneWidget);
    });
  }
}
