// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/ui/tv_typing_overlay.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/add_config_flow.dart';
import '../add_config_stepper.dart';

/// Types a link or a config into the add flow in K34's overlay (TV20, and the
/// config text of TV21), taking what is saved as a paste is taken. One that
/// reads is the flow's text from then on; one that does not keeps the overlay
/// open with the field's message, and an empty one acts as Cancel. Whatever
/// does not read leaves the flow with the text it had before. Text the flow
/// already holds is not read again: [AddConfigFlow.load] drops the read it has
/// before it puts the text back, and the same text does not read a second time.
///
/// Answers what the saved text was read as.
Future<LoadedText> typeIntoAddConfig(
  BuildContext context,
  AddConfigFlow flow,
) async {
  final t = context.t;
  final before = flow.input.text;
  var loaded = LoadedText.nothing;

  await showTvTypingOverlay(
    context,
    label: t.addConfig.tvFieldPlaceholder,
    initialText: before,
    wide: true,
    multiline: before.contains('\n'),
    commit: (text) async {
      TvTypingOutcome refused() => TvTypingRefused(switch (flow.fieldError) {
        AddConfigFieldError.encrypted => t.addConfig.cryptUnsupported,
        _ => t.configImport.malformedLink,
      });
      if (text.trim().isEmpty) return const TvTypingLeftAlone();
      if (text == flow.input.text) {
        if (flow.canSubmit) {
          loaded = LoadedText.reads;
          return const TvTypingWritten();
        }
        return refused();
      }
      loaded = await flow.load(text);
      if (loaded != LoadedText.unreadable) return const TvTypingWritten();
      return refused();
    },
  );

  if (loaded != LoadedText.reads && flow.input.text != before) {
    if (before.trim().isEmpty) {
      flow.input.clear();
    } else {
      await flow.load(before);
    }
  }
  return loaded;
}

/// The stop K7's config text stands in on the television: OK types it in K34's
/// overlay, and the editor inside is for the eye.
AddConfigFieldStop tvAddConfigFieldStop(AddConfigFlow flow) =>
    (context, field) => TvFocusBox(
      label: context.t.addConfig.tvFieldPlaceholder,
      radius: context.tokens.metrics.roundControl,
      enabled: !flow.fieldLocked,
      onSelect: () => unawaited(typeIntoAddConfig(context, flow)),
      builder: (context, focused) => IgnorePointer(child: field),
    );
