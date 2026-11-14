// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';
import 'config_syntax.dart';

/// The text controller of the config editor: it draws its value through the
/// `--syntax-*` colours (F2, *Config editor*). The colouring is a text span, so
/// the caret, the selection and the IME work on the plain value.
class ConfigEditingController extends TextEditingController {
  ConfigEditingController({super.text});

  String? _spannedText;
  List<ConfigSyntaxSpan> _spans = const [];

  /// The coloured runs of the current value, worked out once per change.
  List<ConfigSyntaxSpan> get spans {
    if (_spannedText != text) {
      _spannedText = text;
      _spans = highlightConfig(text);
    }
    return _spans;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final runs = spans;
    final composing =
        withComposing && value.composing.isValid && !value.composing.isCollapsed
            ? value.composing
            : null;
    if (runs.isEmpty && composing == null) {
      return TextSpan(style: style, text: text);
    }

    final colors = context.tokens.colors;
    final composingStyle = const TextStyle(
      decoration: TextDecoration.underline,
    );
    // One style object per kind: a span of ten thousand costs the engine a
    // style push each, so the runs are fewer and the styles shared.
    final styles = {
      for (final kind in ConfigSyntaxKind.values)
        kind: TextStyle(color: configSyntaxColor(colors, kind)),
    };
    final children = <InlineSpan>[];

    void emit(int from, int to, TextStyle? runStyle) {
      if (to <= from) return;
      if (composing == null || to <= composing.start || from >= composing.end) {
        children.add(TextSpan(text: text.substring(from, to), style: runStyle));
        return;
      }
      final cuts = [
        from,
        if (composing.start > from && composing.start < to) composing.start,
        if (composing.end > from && composing.end < to) composing.end,
        to,
      ];
      for (var index = 0; index + 1 < cuts.length; index++) {
        final inside =
            cuts[index] >= composing.start && cuts[index + 1] <= composing.end;
        children.add(
          TextSpan(
            text: text.substring(cuts[index], cuts[index + 1]),
            style: (runStyle ?? const TextStyle()).merge(
              inside ? composingStyle : null,
            ),
          ),
        );
      }
    }

    // Blanks between two runs carry no colour of their own, so they ride on the
    // run before them and the same kind of run joins into one.
    var cursor = 0;
    ConfigSyntaxKind? openKind;
    var openStart = 0;
    var openEnd = 0;
    void closeOpen() {
      if (openKind != null) emit(openStart, openEnd, styles[openKind]);
      openKind = null;
    }

    for (final run in runs) {
      // A kind that reads in the text's own colour (keys, in every theme) is
      // plain text, so it adds no span.
      if (styles[run.kind]!.color == style?.color) continue;
      final blankGap = _isBlank(cursor, run.start);
      if (openKind != null && blankGap) {
        if (openKind == run.kind) {
          openEnd = run.end;
          cursor = run.end;
          continue;
        }
        openEnd = run.start;
        closeOpen();
      } else {
        closeOpen();
        emit(cursor, run.start, null);
      }
      openKind = run.kind;
      openStart = run.start;
      openEnd = run.end;
      cursor = run.end;
    }
    closeOpen();
    emit(cursor, text.length, null);
    return TextSpan(style: style, children: children);
  }

  bool _isBlank(int from, int to) {
    for (var index = from; index < to; index++) {
      final unit = text.codeUnitAt(index);
      if (unit != 0x20 && unit != 0x09 && unit != 0x0A && unit != 0x0D) {
        return false;
      }
    }
    return true;
  }
}

/// The `--syntax-*` colour a [kind] reads in.
Color configSyntaxColor(GlitchColors colors, ConfigSyntaxKind kind) =>
    switch (kind) {
      ConfigSyntaxKind.section => colors.syntaxSection,
      ConfigSyntaxKind.key => colors.syntaxKey,
      ConfigSyntaxKind.punctuation => colors.syntaxPunctuation,
      ConfigSyntaxKind.string => colors.syntaxString,
      ConfigSyntaxKind.number => colors.syntaxNumber,
      ConfigSyntaxKind.comment => colors.syntaxComment,
    };
