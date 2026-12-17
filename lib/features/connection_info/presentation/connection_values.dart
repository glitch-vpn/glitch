// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/l10n/connection_status_text.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';

/// The words K22 writes for a phase: the status line's, except that a
/// client with no session reads "Disconnected" here.
String phaseWord(Translations translations, ConnectionPhase phase) =>
    phase == ConnectionPhase.disconnected
        ? translations.connectionInfo.state.disconnected
        : connectionStatusWord(translations, phase);

Color phaseColor(GlitchColors colors, ConnectionPhase phase) => switch (phase) {
  ConnectionPhase.connected ||
  ConnectionPhase.switching => colors.accentGreenFg,
  ConnectionPhase.connecting ||
  ConnectionPhase.disconnecting => colors.warningFg,
  ConnectionPhase.error => colors.dangerFg,
  ConnectionPhase.disconnected => colors.mutedFg,
};

String addressPhrase(Translations translations, AddressPhrase phrase) {
  final phrases = translations.connectionInfo.address;
  return switch (phrase) {
    AddressPhrase.pending => phrases.pending,
    AddressPhrase.disabled => phrases.disabled,
    AddressPhrase.absent => phrases.absent,
    AddressPhrase.failed => phrases.failed,
  };
}

/// A session value that has nothing to show: `-` in `muted-fg`, code-s.
class NoValue extends StatelessWidget {
  const NoValue({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      '-',
      maxLines: 1,
      style: tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg),
    );
  }
}

/// An exit address in code-s `fg`, or its family's phrase in body-s `muted-fg`.
///
/// [wraps] is the connection card: a reported address takes another line when
/// it does not fit, because an address is read by eye and is never cut. The
/// strip leaves it false; that slot is one line high.
class AddressValue extends StatelessWidget {
  const AddressValue({required this.reading, this.wraps = false, super.key});

  final AddressReading reading;

  /// Whether a reported address may take another line instead of an ellipsis.
  final bool wraps;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (text, style) = switch (reading) {
      AddressReported(:final value) => (
        value,
        tokens.typography.codeS.copyWith(color: tokens.colors.fg),
      ),
      AddressUnavailable(:final phrase) => (
        addressPhrase(context.t, phrase),
        tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
      ),
    };
    final breakLine = wraps && reading is AddressReported;
    return Text(
      breakLine ? _withBreakOpportunities(text) : text,
      maxLines: breakLine ? null : 1,
      softWrap: breakLine,
      overflow: breakLine ? TextOverflow.clip : TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: style,
      semanticsLabel: text,
    );
  }
}

/// Break opportunities between the characters of an address, so a line that
/// cannot hold it continues on the next line instead of cutting it. An
/// address is one token, so it breaks only when it is wider than the line.
String _withBreakOpportunities(String text) {
  if (text.length < 2) return text;
  final buffer = StringBuffer(text[0]);
  for (var index = 1; index < text.length; index++) {
    buffer
      ..write('\u200B')
      ..write(text[index]);
  }
  return buffer.toString();
}

/// A session figure in code-s `fg`.
class SessionFigure extends StatelessWidget {
  const SessionFigure(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      text,
      maxLines: 1,
      style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
    );
  }
}
