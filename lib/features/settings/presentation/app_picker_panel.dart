// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';
import '../../../core/ui/glitch_button.dart';
import '../application/app_picker_controller.dart';
import '../application/process_picker_controller.dart';
import 'app_choice_row.dart';
import 'app_search_line.dart';
import 'process_picker_parts.dart';

/// The routing app/process picker as panel content: a tap on an app calls
/// [onSelected]. A caller already inside a panel shows it as a step of that
/// panel, with [onBack] returning to its own step and [holdsChoice] saying
/// whether that step holds a choice. An `app` rule's picker is a fixed box under
/// a search field; a `process` rule's, on the desktop, is lazy rows filling the
/// drawer with «Browse…» pinned under them.
GlitchPanelContent appPickerContent(
  BuildContext context, {
  required RuleKind kind,
  required ValueChanged<PickableApp> onSelected,
  VoidCallback? onBack,
  bool? holdsChoice,
}) {
  final labels = context.t.settings.routing;

  return switch (kind) {
    RuleKind.process => GlitchPanelContent.slivers(
      title: labels.chooseProcesses,
      icon: context.tokens.icons.selectApp,
      bodyKey: 'picker',
      onBack: onBack,
      holdsChoice: holdsChoice,
      slivers: [ProcessPickerSlivers(onSelected: onSelected)],
      footer: _BrowseFooter(onSelected: onSelected),
    ),
    _ => GlitchPanelContent(
      title: labels.chooseApps,
      icon: context.tokens.icons.selectApp,
      bodyKey: 'picker',
      onBack: onBack,
      holdsChoice: holdsChoice,
      body: AppPickerBody(onSelected: onSelected),
    ),
  };
}

/// An `app` rule's picker body: a search field over a fixed box of rows.
class AppPickerBody extends ConsumerWidget {
  const AppPickerBody({required this.onSelected, super.key});

  static const visibleRows = 5.5;

  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final labels = context.t.settings.routing;
    final state = ref.watch(appPickerControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchLine(
          placeholder: labels.appPicker.search,
          onChanged: ref.read(appPickerControllerProvider.notifier).search,
        ),
        SizedBox(height: metrics.spacingSm),
        // A fixed list area — not one that grows with the result count — so
        // narrowing the search does not resize the container.
        SizedBox(
          height: metrics.listRowTall * visibleRows,
          child: switch (state) {
            AppPickerLoading() => const _Centered(child: GlitchLoader()),
            AppPickerUnavailable(:final failure) => _Note(
              failure.localized(context.t),
            ),
            AppPickerReady(:final apps) when apps.isEmpty => _Note(
              labels.appPicker.empty,
            ),
            AppPickerReady(:final apps, :final icons) => CustomScrollView(
              primary: false,
              slivers: [
                GlitchLazySliver(
                  itemCount: apps.length,
                  gap: metrics.listGap,
                  itemKey: (index) => ValueKey(apps[index].value),
                  itemBuilder: (context, index) {
                    final app = apps[index];
                    return AppChoiceRow(
                      app: app,
                      checked: null,
                      icon: icons[app.iconKey],
                      onTap: () => onSelected(app),
                    );
                  },
                ),
              ],
            ),
          },
        ),
      ],
    );
  }
}

/// A `process` rule's search line with «Installed | Running» and its rows, the
/// drawer's one lazy list; a typed name ends the list as «Use $name».
class ProcessPickerSlivers extends ConsumerStatefulWidget {
  const ProcessPickerSlivers({required this.onSelected, super.key});

  final ValueChanged<PickableApp> onSelected;

  @override
  ConsumerState<ProcessPickerSlivers> createState() =>
      _ProcessPickerSliversState();
}

class _ProcessPickerSliversState extends ConsumerState<ProcessPickerSlivers> {
  String _query = '';

  void _search(String query) {
    setState(() => _query = query);
    ref.read(appPickerControllerProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final labels = context.t.settings.routing;
    final picker = ref.watch(processPickerControllerProvider);
    final state = openProcessList(
      ref.watch(appPickerControllerProvider),
      picker,
      _query,
    );
    final apps = switch (state) {
      AppPickerReady(:final apps) => apps,
      _ => const <PickableApp>[],
    };
    final icons = switch (state) {
      AppPickerReady(:final icons) => icons,
      _ => const <String, Uint8List>{},
    };
    final offer =
        state is AppPickerLoading
            ? null
            : typedProcessOffer(_query, [for (final app in apps) app.value]);

    final search = SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(bottom: metrics.spacingSm),
        child: ProcessSearchLine(
          source: picker.source,
          onQuery: _search,
          onSource:
              (source) => ref
                  .read(processPickerControllerProvider.notifier)
                  .select(source),
        ),
      ),
    );

    final Widget rows = switch (state) {
      AppPickerLoading() => const SliverToBoxAdapter(
        child: _Centered(child: GlitchLoader()),
      ),
      AppPickerUnavailable(:final failure) when offer == null =>
        SliverToBoxAdapter(child: _Note(failure.localized(context.t))),
      AppPickerReady() when apps.isEmpty && offer == null => SliverToBoxAdapter(
        child: _Note(labels.appPicker.empty),
      ),
      _ => SliverList.separated(
        itemCount: apps.length + (offer == null ? 0 : 1),
        separatorBuilder: (_, _) => SizedBox(height: metrics.listGap),
        itemBuilder: (context, index) {
          if (index == apps.length) {
            final name = offer!;
            return UseNameRow(name: name, onTap: () => _pick(name));
          }
          final app = apps[index];
          return AppChoiceRow(
            app: app,
            checked: null,
            icon: icons[app.iconKey],
            detail: switch (picker.source) {
              ProcessSource.running => AppRowDetail.path,
              ProcessSource.installed => AppRowDetail.value,
            },
            onTap: () => widget.onSelected(app),
          );
        },
      ),
    };

    return SliverMainAxisGroup(slivers: [search, rows]);
  }

  void _pick(String name) => widget.onSelected(_namedProcess(name));
}

PickableApp _namedProcess(String name) =>
    PickableApp(value: name, label: name, subtitle: null, iconKey: name);

/// The drawer's footer: «Browse…» takes a name from a file and picks it at
/// once, as a tap on a row does.
class _BrowseFooter extends ConsumerWidget {
  const _BrowseFooter({required this.onSelected});

  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: GlitchButton.link(
      label: context.t.settings.routing.wizard.browse,
      onPressed: () async {
        final name =
            await ref.read(processPickerControllerProvider.notifier).browse();
        if (name != null) onSelected(_namedProcess(name));
      },
    ),
  );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.tokens.metrics.spacingLg),
    child: Center(child: child),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingSm,
        vertical: tokens.metrics.spacingLg,
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
      ),
    );
  }
}
