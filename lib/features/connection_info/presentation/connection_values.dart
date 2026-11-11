// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';

/// The words K22 writes for a phase, `connectionInfo.state`.
String phaseWord(Translations translations, ConnectionPhase phase) {
  final words = translations.connectionInfo.state;
  return switch (phase) {
    ConnectionPhase.connected => words.connected,
    ConnectionPhase.connecting => words.connecting,
    ConnectionPhase.disconnecting => words.disconnecting,
    ConnectionPhase.disconnected => words.disconnected,
    ConnectionPhase.error => words.error,
  };
}

Color phaseColor(GlitchColors colors, ConnectionPhase phase) => switch (phase) {
  ConnectionPhase.connected => colors.accentGreen,
  ConnectionPhase.connecting ||
  ConnectionPhase.disconnecting => colors.accentYellow,
  ConnectionPhase.error => colors.danger,
  ConnectionPhase.disconnected => colors.mutedFg,
};

String addressPhrase(Translations translations, AddressPhrase phrase) {
  final phrases = translations.connectionInfo.address;
  return switch (phrase) {
    AddressPhrase.pending => phrases.pending,
    AddressPhrase.unsupported => phrases.unsupported,
    AddressPhrase.disabled => phrases.disabled,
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
