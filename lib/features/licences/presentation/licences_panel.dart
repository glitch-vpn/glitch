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
/// with its text under ← (NS11, NM46), and ← and the system's back return to
/// the list where it was left.
Future<void> showLicencesPanel(BuildContext context) {
  // The registry is read once for the panel's life, so that a return from a
  // text does not read it again.
  final catalogue = ProviderScope.containerOf(
    context,
  ).listen(licenceCatalogueProvider, (_, _) {});
  final open = ValueNotifier<LicenceItem?>(null);
  final listScroll = _PlacedScrollController();
  final textScroll = _PlacedScrollController();

  void openText(LicenceItem item) {
    if (listScroll.hasClients) listScroll.placeNext = listScroll.offset;
    open.value = item;
  }

  void backToList() => open.value = null;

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
          onBack: backToList,
          scrollController: textScroll,
          slivers: [
            // The system's back leaves the text for the list, as ← does.
            PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) backToList();
              },
              child: LicenceTextSliver(texts: item.texts),
            ),
          ],
        );
      }
      return GlitchPanelContent.slivers(
        title: labels.title,
        icon: panel.tokens.icons.description,
        bodyKey: 'list',
        focusesField: false,
        scrollController: listScroll,
        slivers: [LicencesSlivers(onOpen: openText)],
      );
    },
  ).whenComplete(() {
    catalogue.close();
    open.dispose();
    listScroll.dispose();
    textScroll.dispose();
  });
}

/// A scroll controller whose next scroll view starts at [placeNext], so that a
/// list can come back where it was left.
class _PlacedScrollController extends ScrollController {
  double placeNext = 0;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => ScrollPositionWithSingleContext(
    physics: physics,
    context: context,
    initialPixels: placeNext,
  );
}

/// The list: the note, then one block per group, its rows built as they come
/// into view.
class LicencesSlivers extends ConsumerWidget {
  const LicencesSlivers({required this.onOpen, super.key});

  final ValueChanged<LicenceItem> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;

    return ref
        .watch(licenceCatalogueProvider)
        .when(
          loading:
              () => const SliverToBoxAdapter(
                child: Center(child: GlitchLoader()),
              ),
          error:
              (_, _) => SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spacingSm,
                  children: [
                    const LicencesNote(),
                    GlitchButton.secondary(
                      label: context.t.storeFailure.retry,
                      onPressed: () => ref.invalidate(licenceCatalogueProvider),
                    ),
                  ],
                ),
              ),
          data:
              (loaded) => SliverMainAxisGroup(
                slivers: [
                  const SliverToBoxAdapter(child: LicencesNote()),
                  for (final group in LicenceGroup.values)
                    if (loaded.groups[group]! case final items
                        when items.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: metrics.spacingLg,
                            bottom: metrics.spacingSm,
                          ),
                          child: GlitchSectionTitle(
                            licenceGroupTitle(context.t, group),
                          ),
                        ),
                      ),
                      GlitchSettingsGroupSliver(
                        itemCount: items.length,
                        itemBuilder:
                            (context, index) => GlitchSettingsRow(
                              label: items[index].name,
                              value: items[index].licence,
                              trail: GlitchRowTrail.link,
                              onTap: () => onOpen(items[index]),
                            ),
                      ),
                    ],
                ],
              ),
        );
  }
}

/// The title of a group's block in the list.
String licenceGroupTitle(Translations t, LicenceGroup group) {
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

/// One licence's text: its paragraphs in full, each indented by the level the
/// registry's parse found, and a line between the several texts a package may
/// hold. Built as they scroll into view, since a licence runs to hundreds of
/// paragraphs.
class LicenceTextSliver extends StatelessWidget {
  const LicenceTextSliver({required this.texts, super.key});

  final List<List<LicenceParagraph>> texts;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    // A null stands for the line between two texts.
    final rows = <LicenceParagraph?>[
      for (final (index, text) in texts.indexed) ...[
        if (index > 0) null,
        ...text,
      ],
    ];

    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final paragraph = rows[index];
        if (paragraph == null) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingLg),
            child: SizedBox(
              height: scale,
              child: ColoredBox(color: tokens.colors.border),
            ),
          );
        }
        final first = index == 0 || rows[index - 1] == null;
        return Padding(
          padding: EdgeInsets.only(
            top: first ? 0 : tokens.metrics.spacingSm,
            left: paragraph.indent * tokens.metrics.spacingMd,
          ),
          child: Text(
            paragraph.text,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
        );
      },
    );
  }
}
