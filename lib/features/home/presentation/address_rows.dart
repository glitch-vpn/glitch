// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../i18n/translations.g.dart';

/// The longest part of a revealed address that is drawn; the copy button
/// still copies all of it.
const _maximumRevealedAddress = 2048;

/// An address or a resolver in `code-s`, wrapping where it must and never cut,
/// or on one line with an ellipsis where it is masked.
class AddressValueText extends StatelessWidget {
  const AddressValueText({required this.text, this.oneLine = false, super.key});

  final String text;
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: oneLine ? 1 : null,
      overflow: oneLine ? TextOverflow.ellipsis : TextOverflow.clip,
      style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
    );
  }
}

/// A subscription's address as an F19 value row: [maskedText] on one line, or
/// [revealedText] in full once the user has asked for it, with show or hide and
/// copy at the right. The address is a credential, so the caller says where it
/// comes from and when.
class SubscriptionAddressRow extends StatelessWidget {
  const SubscriptionAddressRow({
    required this.label,
    required this.maskedText,
    required this.revealedText,
    required this.onToggle,
    required this.onCopy,
    super.key,
  });

  final String label;
  final String maskedText;

  /// Null while the address is masked.
  final String? revealedText;
  final VoidCallback onToggle;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final accessibility = context.t.accessibility;
    final revealed = revealedText;

    return GlitchSettingsValueRow(
      label: label,
      actions: [
        GlitchButton.icon(
          icon:
              revealed != null
                  ? tokens.icons.addressShown
                  : tokens.icons.addressMasked,
          semanticLabel:
              revealed != null
                  ? accessibility.hideAddress
                  : accessibility.showAddress,
          onPressed: onToggle,
        ),
        GlitchButton.icon(
          icon: tokens.icons.copy,
          semanticLabel: accessibility.copy,
          confirmsCopy: true,
          onPressed: onCopy,
        ),
      ],
      child:
          revealed != null
              ? AddressValueText(
                text: clampedForDisplay(
                  revealed,
                  maximum: _maximumRevealedAddress,
                ),
              )
              : AddressValueText(text: maskedText, oneLine: true),
    );
  }
}

/// One section: its overline, then its rows in one F19 block.
class DetailsSection extends StatelessWidget {
  const DetailsSection({required this.title, required this.rows, super.key});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => GlitchSection(
    title: title,
    children: [GlitchSettingsGroup(children: rows)],
  );
}

/// The TLS fingerprint as an F19 value row over a compact K14 select: «From
/// the settings» first, then [names], and [alsoOffered] when it is none of
/// them, so a value a link names is always on offer.
class TlsFingerprintRow extends StatelessWidget {
  const TlsFingerprintRow({
    required this.value,
    required this.names,
    required this.onChanged,
    this.alsoOffered,
    super.key,
  });

  final String? value;
  final List<String> names;
  final String? alsoOffered;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final translations = context.t.subscriptionDetails;

    return GlitchSettingsValueRow(
      label: translations.row.tlsFingerprint,
      control: true,
      child: GlitchSelect<String?>(
        compact: true,
        value: value,
        options: [
          (value: null, label: translations.fromSettings),
          if (alsoOffered != null && !names.contains(alsoOffered))
            (value: alsoOffered, label: alsoOffered!),
          for (final name in names) (value: name, label: name),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
