// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/utils/open_url.dart';
import '../../../i18n/translations.g.dart';
import '../application/licence_catalogue_provider.dart';
import '../data/component_licences.dart';
import '../data/licence_catalogue.dart';

/// K20's open-source licences: the list in the F12 drawer on the desktop
/// (NS10) and the F6 sheet on the phone (NM44). A row replaces the content
/// with its text under ← (NS11, NM46).
Future<void> showLicencesPanel(BuildContext context) {
  final open = ValueNotifier<LicenceItem?>(null);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: open,
    builder: (panel) {
      final labels = panel.t.settings.about.licences;

      if (open.value case final item?) {
        return GlitchPanelContent.slivers(
          title: item.name,
          bodyKey: 'text:${item.name}',
          focusesField: false,
          onBack: () => open.value = null,
          slivers: [LicenceTextSliver(paragraphs: item.paragraphs)],
        );
      }
      return GlitchPanelContent(
        title: labels.title,
        icon: panel.tokens.icons.description,
        bodyKey: 'list',
        focusesField: false,
        body: LicencesList(onOpen: (item) => open.value = item),
      );
    },
  ).whenComplete(open.dispose);
}

/// The list: the note, then one section per group.
class LicencesList extends ConsumerWidget {
  const LicencesList({required this.onOpen, super.key});

  final ValueChanged<LicenceItem> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(licenceCatalogueProvider);

    return catalogue.when(
      loading: () => const Center(child: GlitchLoader()),
      error: (_, _) => const LicencesNote(),
      data:
          (loaded) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.tokens.metrics.spacingLg,
            children: [
              const LicencesNote(),
              for (final group in LicenceGroup.values)
                if (loaded.groups[group]! case final items
                    when items.isNotEmpty)
                  GlitchSection(
                    title: _groupTitle(context.t, group),
                    children: [
                      GlitchSettingsGroup(
                        children: [
                          for (final item in items)
                            GlitchSettingsRow(
                              label: item.name,
                              value: item.licence,
                              trail: GlitchRowTrail.link,
                              onTap: () => onOpen(item),
                            ),
                        ],
                      ),
                    ],
                  ),
            ],
          ),
    );
  }
}

String _groupTitle(Translations t, LicenceGroup group) {
  final titles = t.settings.about.licences.groups;
  return switch (group) {
    LicenceGroup.app => titles.app,
    LicenceGroup.core => titles.core,
    LicenceGroup.fonts => titles.fonts,
    LicenceGroup.packages => titles.packages,
  };
}

/// The line at the top of the list: the app as distributed is a GPL-3.0
/// combined work, and the link goes to its source at this version's tag.
class LicencesNote extends ConsumerWidget {
  const LicencesNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.about.licences;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          labels.note,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
        GlitchButton.link(
          label: labels.sourceCode,
          external: true,
          onPressed: () => openExternalUrl(ref.read(licencesSourceUrlProvider)),
        ),
      ],
    );
  }
}

/// One licence's text: the paragraphs in full, 12 apart, built as they scroll
/// into view since a licence runs to hundreds.
class LicenceTextSliver extends StatelessWidget {
  const LicenceTextSliver({required this.paragraphs, super.key});

  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SliverList.separated(
      itemCount: paragraphs.length,
      separatorBuilder: (_, _) => SizedBox(height: tokens.metrics.spacingSm),
      itemBuilder:
          (_, index) => Text(
            paragraphs[index],
            style: tokens.typography.body.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
    );
  }
}
