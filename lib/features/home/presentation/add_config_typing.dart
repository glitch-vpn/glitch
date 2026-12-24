// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/ui/remote_controls.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';

/// Types a link or a config into the add flow with the remote's `type` (TV20,
/// and the config text of TV21), taking what is saved as a paste is taken.
/// One that reads is the flow's text from then on; one that does not is
/// refused with the field's message, and an empty one acts as Cancel. Whatever
/// does not read leaves the flow with the text it had before.
/// [AddConfigFlow.load] drops the read it has before it puts the text back, so
/// text the flow already holds is left as it is.
///
/// Answers what the saved text was read as.
Future<LoadedText> typeIntoAddConfig(
  BuildContext context,
  AddConfigFlow flow,
  RemoteControls remote,
) async {
  final t = context.t;
  final before = flow.input.text;
  var loaded = LoadedText.nothing;

  await remote.type(
    context,
    label: t.addConfig.tvFieldPlaceholder,
    initialText: before,
    wide: true,
    multiline: before.contains('\n'),
    commit: (text) async {
      RemoteTypingOutcome refused() =>
          RemoteTypingRefused(switch (flow.fieldError) {
            AddConfigFieldError.encrypted => t.addConfig.appLinks(
              app: flow.encryptedFor!,
            ),
            AddConfigFieldError.several => t.addConfig.oneLinkOnly,
            _ => t.configImport.malformedLink,
          });
      if (text.trim().isEmpty) return const RemoteTypingLeftAlone();
      if (text == flow.input.text) {
        if (flow.canSubmit) {
          loaded = LoadedText.reads;
          return const RemoteTypingWritten();
        }
        return refused();
      }
      loaded = await flow.load(text);
      if (loaded != LoadedText.unreadable) return const RemoteTypingWritten();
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
