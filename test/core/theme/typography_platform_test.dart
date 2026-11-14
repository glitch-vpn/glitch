// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// A role's laid-out metrics cannot tell a property it leaves to the platform's
// text theme from one it names, so this compares the style Flutter resolves
// for a `Text` — the role merged onto what the platform supplies — as well as
// the box it lays out. The fonts of the golden harness are not loaded here:
// the metrics are the fallback font's, equal only if the styles are.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_theme.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/glitch_typography.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';

const _platforms = [
  TargetPlatform.android,
  TargetPlatform.windows,
  TargetPlatform.iOS,
];

final _roles = <String, TextStyle Function(GlitchTypography)>{
  'display': (t) => t.display,
  'headline': (t) => t.headline,
  'title': (t) => t.title,
  'label': (t) => t.label,
  'rowTitle': (t) => t.rowTitle,
  'labelS': (t) => t.labelS,
  'overline': (t) => t.overline,
  'body': (t) => t.body,
  'bodyS': (t) => t.bodyS,
  'code': (t) => t.code,
  'codeS': (t) => t.codeS,
  'codeL': (t) => t.codeL,
  'micro': (t) => t.micro,
  'connectLabel': (t) => t.connectLabel,
};

Future<(TextStyle, Size)> _resolve(
  WidgetTester tester,
  TargetPlatform platform,
  TextStyle Function(GlitchTypography) role,
) async {
  // The theme resolves Material's text theme for the platform when it is built.
  debugDefaultTargetPlatformOverride = platform;
  final theme = glitchTheme(ThemeVariant.dark);
  debugDefaultTargetPlatformOverride = null;

  await tester.pumpWidget(
    MaterialApp(
      theme: theme.copyWith(platform: platform),
      home: Scaffold(
        body: Center(
          child: Builder(
            builder:
                (context) => Text(
                  'SERVER Ping 0123',
                  key: const ValueKey('subject'),
                  style: role(context.tokens.typography),
                ),
          ),
        ),
      ),
    ),
  );

  final paragraph = tester.widget<RichText>(
    find.descendant(
      of: find.byKey(const ValueKey('subject')),
      matching: find.byType(RichText),
    ),
  );
  return (
    paragraph.text.style!,
    tester.getSize(find.byKey(const ValueKey('subject'))),
  );
}

void main() {
  for (final MapEntry(key: name, value: role) in _roles.entries) {
    testWidgets('$name resolves the same on every platform', (tester) async {
      final (androidStyle, androidSize) = await _resolve(
        tester,
        TargetPlatform.android,
        role,
      );

      for (final platform in _platforms.skip(1)) {
        final (style, size) = await _resolve(tester, platform, role);

        expect(style, androidStyle, reason: '$platform');
        expect(size, androidSize, reason: '$platform');
      }
    });
  }
}
