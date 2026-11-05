// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_radio.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../i18n/translations.g.dart';

enum _Source { empty, link }

/// K16's «New group»: a name and where its rules come from — empty, or a
/// routing link. A group made here is the user's own, placed last in the order.
Future<void> showNewGroup(BuildContext context, WidgetRef ref) {
  final draft = _NewGroupDraft();
  final labels = context.t.settings.routing;
  final report = repositoryFailureReporter(context);
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final rules = ref.read(ruleRepositoryProvider);
  final fetcher = ref.read(geoGroupFetcherProvider);
  final defaultTitle = labels.userRules;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: draft,
    builder:
        (panelContext) => GlitchPanelContent(
          title: labels.group.kNew,
          bodyKey: 'new-group',
          body: _NewGroupBody(draft: draft),
          footer: GlitchButton.secondary(
            label: labels.newGroup.create,
            block: true,
            loading: draft.creating,
            onPressed:
                draft.canCreate
                    ? () async {
                      draft.creating = true;
                      draft.notifyListeners();
                      final Result<int, RepositoryFailure> result;
                      if (draft.source == _Source.empty) {
                        result = await rules.createEmptyGroup(
                          draft.name.text,
                          defaultGroupTitle: defaultTitle,
                        );
                      } else {
                        final read = await _readLink(
                          draft.link.text,
                          toasts,
                          translations,
                        );
                        if (read == null) {
                          draft.creating = false;
                          draft.notifyListeners();
                          return;
                        }
                        result = await rules.createGroupFromRoutingLink(
                          read,
                          draft.name.text,
                          defaultGroupTitle: defaultTitle,
                        );
                      }
                      draft.creating = false;
                      draft.notifyListeners();
                      if (result is Err<int, RepositoryFailure> &&
                          result.failure is RuleGroupNameTaken) {
                        draft.nameTaken = true;
                        draft.notifyListeners();
                        return;
                      }
                      report(result);
                      if (result is Ok) {
                        fetcher.scheduleImportedGroups();
                        if (panelContext.mounted) {
                          closeGlitchPanel(panelContext);
                        }
                      }
                    }
                    : null,
          ),
        ),
  ).whenComplete(draft.dispose);
}

Future<RoutingLinkImport?> _readLink(
  String raw,
  GlitchToastMessenger? toasts,
  Translations translations,
) async {
  final incoming = await readIncomingLink(raw.trim());
  if (incoming is! IncomingRoutingProfile) {
    toasts?.show(
      type: GlitchToastType.warning,
      message: translations.routingLink.refused.profile,
    );
    return null;
  }
  final read = await readRoutingLinkOnWorker(incoming.json);
  switch (read) {
    case null:
      toasts?.show(
        type: GlitchToastType.warning,
        message: translations.routingLink.refused.profile,
      );
      return null;
    case Err(:final failure):
      toasts?.show(
        type: GlitchToastType.warning,
        message: failure.localized(translations),
      );
      return null;
    case Ok(:final value):
      return value;
  }
}

class _NewGroupDraft extends ChangeNotifier {
  _NewGroupDraft() {
    name.addListener(_changed);
    link.addListener(_changed);
  }

  final name = TextEditingController();
  final link = TextEditingController();
  _Source source = _Source.empty;
  bool creating = false;
  bool nameTaken = false;
  String _lastName = '';

  bool get canCreate =>
      name.text.trim().isNotEmpty &&
      !creating &&
      (source == _Source.empty || link.text.trim().isNotEmpty);

  void _changed() {
    if (name.text != _lastName) {
      _lastName = name.text;
      nameTaken = false;
    }
    notifyListeners();
  }

  void pick(_Source next) {
    source = next;
    notifyListeners();
  }

  @override
  void notifyListeners() => super.notifyListeners();

  @override
  void dispose() {
    name.dispose();
    link.dispose();
    super.dispose();
  }
}

class _NewGroupBody extends StatelessWidget {
  const _NewGroupBody({required this.draft});

  final _NewGroupDraft draft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;

    Widget choice(_Source value, String label) => GlitchSurface(
      calm: tokens.colors.surface,
      onTap: () => draft.pick(value),
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: SizedBox(
        height: tokens.metrics.listRow,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Row(
            spacing: tokens.metrics.spacingSm,
            children: [
              GlitchRadio(value: draft.source == value),
              Expanded(
                child: Text(
                  label,
                  style: tokens.typography.rowTitle.copyWith(
                    color: tokens.colors.fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          labels.newGroup.name,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        GlitchField(
          type: GlitchFieldType.appInput,
          controller: draft.name,
          tone: draft.nameTaken ? GlitchFieldTone.error : GlitchFieldTone.none,
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.newGroup.rules,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        choice(_Source.empty, labels.newGroup.empty),
        choice(_Source.link, labels.newGroup.fromLink),
        if (draft.source == _Source.link)
          Padding(
            padding: EdgeInsets.only(left: tokens.metrics.spacing2xl - 8),
            child: GlitchField(
              type: GlitchFieldType.appInput,
              controller: draft.link,
            ),
          ),
      ],
    );
  }
}
