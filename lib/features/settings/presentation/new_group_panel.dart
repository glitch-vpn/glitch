// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/failure_reporter.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/control_semantics.dart';
import '../../../core/ui/disposes_with.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_radio.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/utils/picked_text_file.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../application/profile_files.dart';
import '../application/routing_notifier.dart';
import '../application/server_group_choices.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../i18n/translations.g.dart';
import 'applies_to.dart' show groupScopeLabel;
import 'routing_import_panel.dart' show RoutingFileContents;

enum _Source { empty, group, file, link }

/// K16's «New group»: a name and where its rules come from — empty, a copy of
/// another group's rules, a file of the routing profile, or a routing link. A
/// group made here is the user's own, placed last in the order, and applies to
/// every server until its «Applies to» is changed.
Future<void> showNewGroup(BuildContext context, WidgetRef ref) {
  final draft = _NewGroupDraft();
  final copyable = [
    for (final group
        in ref.read(routingControllerProvider).value?.groups ??
            const <RoutingGroupView>[])
      (
        value: group.id,
        label:
            group.isDefault
                ? context.t.settings.routing.userRules
                : (group.label ?? ''),
      ),
  ];
  draft.copyFrom = copyable.firstOrNull?.value;
  final labels = context.t.settings.routing;
  final report = repositoryFailureReporter(context);
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final rules = ref.read(ruleRepositoryProvider);
  final defaultTitle = labels.userRules;
  final files = ref.read(profileFilesProvider);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: draft,
    builder:
        (panelContext) => GlitchPanelContent(
          title: labels.group.kNew,
          bodyKey: 'new-group',
          holdsChoice: draft.holdsInput,
          body: _NewGroupBody(
            draft: draft,
            copyable: copyable,
            onPickFile:
                () => _pickFile(
                  draft,
                  files,
                  ref.read(serverGroupChoicesProvider),
                  toasts,
                  translations,
                ),
          ),
          footer: DisposesWith(
            notifier: draft,
            child: GlitchButton.secondary(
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
                        } else if (draft.source == _Source.group) {
                          result = await rules.createGroupCopyingRules(
                            sourceGroupId: draft.copyFrom!,
                            name: draft.name.text,
                            defaultGroupTitle: defaultTitle,
                          );
                        } else if (draft.source == _Source.file) {
                          result = await rules.createGroupFromRoutingLink(
                            draft.fileProfile!,
                            draft.name.text,
                            defaultGroupTitle: defaultTitle,
                            serverGroupIds: draft.fileScope,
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
                        if (result is Ok && panelContext.mounted) {
                          closeOwnRoute(panelContext);
                        }
                      }
                      : null,
            ),
          ),
        ),
  );
}

void _refuseProfile(GlitchToastMessenger? toasts, Translations translations) {
  toasts?.show(
    type: GlitchToastType.warning,
    message: translations.routingLink.refused.profile,
  );
}

Future<RoutingLinkImport?> _readLink(
  String raw,
  GlitchToastMessenger? toasts,
  Translations translations,
) async {
  switch (await readIncomingLink(raw.trim())) {
    case IncomingRoutingProfile(:final json):
      return _accepted(
        await readRoutingLinkOnWorker(json),
        toasts,
        translations,
      );
    case IncomingImport() ||
        IncomingConfigs() ||
        IncomingDeviceLink() ||
        IncomingRefused():
      _refuseProfile(toasts, translations);
      return null;
  }
}

/// The profile of [read], or null once a toast says why there is none.
RoutingLinkImport? _accepted(
  Result<RoutingLinkImport, RoutingLinkRefusal>? read,
  GlitchToastMessenger? toasts,
  Translations translations,
) {
  switch (read) {
    case null:
      _refuseProfile(toasts, translations);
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

Future<void> _pickFile(
  _NewGroupDraft draft,
  ProfileFiles files,
  List<ServerGroupChoice> choices,
  GlitchToastMessenger? toasts,
  Translations translations,
) async {
  switch (await files.pick()) {
    case NothingPicked():
      return;
    case PickedUnreadable():
      _refuseProfile(toasts, translations);
      return;
    case PickedText(:final text):
      final read = _accepted(
        await readRoutingFileOnWorker(text),
        toasts,
        translations,
      );
      if (read == null) return;
      final scope = _scopeOnThisDevice(read.appliesTo, choices);
      draft.fileProfile = read;
      draft.fileScope = scope;
      draft.fileScopeLabel = groupScopeLabel(
        translations,
        providerName: null,
        isProvider: false,
        serverGroupIds: scope,
        choices: choices,
      );
      if (draft.name.text.trim().isEmpty) {
        draft.name.text = read.suggestedName ?? '';
      }
      draft.pick(_Source.file);
  }
}

/// The providers a file's group applies to, null for every server. A name that
/// no provider here has, or that several have, adds none: the group never
/// applies to more than it did.
Set<int>? _scopeOnThisDevice(
  List<String>? names,
  List<ServerGroupChoice> choices,
) {
  if (names == null) return null;
  return {
    for (final name in names)
      if (choices.where((choice) => choice.provider.name == name).toList()
          case [final only])
        only.providerId,
  };
}

class _NewGroupDraft extends ChangeNotifier {
  _NewGroupDraft() {
    name.addListener(_changed);
    link.addListener(_changed);
  }

  final name = TextEditingController();
  final link = TextEditingController();
  _Source source = _Source.empty;
  RoutingLinkImport? fileProfile;

  /// Where [fileProfile]'s group will apply on this device, and in words.
  Set<int>? fileScope;
  String fileScopeLabel = '';
  int? copyFrom;
  bool creating = false;
  bool nameTaken = false;
  String _lastName = '';

  bool get holdsInput =>
      name.text.trim().isNotEmpty ||
      link.text.trim().isNotEmpty ||
      source != _Source.empty;

  bool get canCreate =>
      name.text.trim().isNotEmpty &&
      !creating &&
      switch (source) {
        _Source.empty => true,
        _Source.group => copyFrom != null,
        _Source.file => fileProfile != null,
        _Source.link => link.text.trim().isNotEmpty,
      };

  void _changed() {
    if (name.text != _lastName) {
      _lastName = name.text;
      nameTaken = false;
    }
    notifyListeners();
  }

  void pickCopySource(int groupId) {
    copyFrom = groupId;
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
  const _NewGroupBody({
    required this.draft,
    required this.copyable,
    required this.onPickFile,
  });

  final _NewGroupDraft draft;

  /// The groups whose rules can be copied: every one, a provider's included.
  final List<({int value, String label})> copyable;
  final VoidCallback onPickFile;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;

    Widget choice(_Source value, String label) {
      final picked = draft.source == value;
      final onPicked =
          value == _Source.file ? onPickFile : () => draft.pick(value);

      return ControlSemantics(
        oneOfGroup: true,
        checked: picked,
        label: label,
        onTap: onPicked,
        child: GlitchSurface(
          calm: tokens.colors.surface,
          onTap: onPicked,
          decoration:
              (fill, _) => BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tokens.metrics.listRow),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.metrics.spacingSm,
              ),
              child: Row(
                spacing: tokens.metrics.spacingSm,
                children: [
                  GlitchRadio(value: picked),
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
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        ExcludeSemantics(
          child: Text(
            labels.newGroup.name,
            style: tokens.typography.label.copyWith(color: tokens.colors.fg),
          ),
        ),
        GlitchField(
          type: GlitchFieldType.appInput,
          semanticLabel: labels.newGroup.name,
          controller: draft.name,
          tone: draft.nameTaken ? GlitchFieldTone.error : GlitchFieldTone.none,
          message: draft.nameTaken ? context.t.routingImport.nameTaken : null,
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.newGroup.rules,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        choice(_Source.empty, labels.newGroup.empty),
        choice(_Source.group, labels.newGroup.fromGroup),
        if (draft.source == _Source.group && draft.copyFrom != null)
          Padding(
            padding: EdgeInsets.only(left: tokens.metrics.spacing2xl - 8),
            child: GlitchSelect<int>(
              semanticLabel: labels.newGroup.fromGroup,
              value: draft.copyFrom!,
              options: copyable,
              onChanged: draft.pickCopySource,
            ),
          ),
        choice(_Source.file, labels.newGroup.fromFile),
        if (draft.fileProfile case final file?
            when draft.source == _Source.file)
          RoutingFileContents(
            file: file,
            appliesTo: draft.fileScopeLabel,
            providersLeftOut:
                (file.appliesTo?.length ?? 0) - (draft.fileScope?.length ?? 0),
            place: copyable.length + 1,
          ),
        choice(_Source.link, labels.newGroup.fromLink),
        if (draft.source == _Source.link)
          Padding(
            padding: EdgeInsets.only(left: tokens.metrics.spacing2xl - 8),
            child: GlitchField(
              type: GlitchFieldType.appInput,
              semanticLabel: labels.newGroup.fromLink,
              controller: draft.link,
            ),
          ),
      ],
    );
  }
}
