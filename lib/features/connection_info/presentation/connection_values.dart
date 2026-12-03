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
  ConnectionPhase.connected => colors.accentGreenFg,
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
/// One line, ellipsised: an address gives way first.
class AddressValue extends StatelessWidget {
  const AddressValue({required this.reading, super.key});

  final AddressReading reading;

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
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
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
