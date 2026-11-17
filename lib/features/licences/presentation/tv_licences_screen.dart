// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/tv_focus.dart';
import '../../../core/ui/tv_screen.dart';
import '../../../core/ui/tv_settings_rows.dart';
import '../../../i18n/translations.g.dart';
import '../application/licence_catalogue_provider.dart';
import '../data/component_licences.dart';
import '../data/licence_catalogue.dart';
import 'licences_panel.dart';

/// K20's open-source licences on a television (TV40): a screen under Settings
/// from About's row, the note with the source's address written out, then the
/// groups as blocks the D-pad walks. A row opens the licence's text on a screen
/// under this one (TV41).
Future<void> pushTvLicences(BuildContext context) =>
    pushTvScreen<void>(context, (_) => const _TvLicencesScreen());

class _TvLicencesScreen extends ConsumerWidget {
  const _TvLicencesScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings.about.licences;
    final metrics = context.tokens.metrics;
    final room = TvLayout.focusRoom * metrics.scale;

    return TvScreen(
      backLabel: context.t.navigation.settings,
      title: labels.title,
      child: TvFocusRoom(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(room),
              sliver: ref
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
                              const _Note(),
                              GlitchButton.secondary(
                                label: context.t.storeFailure.retry,
                                onPressed:
                                    () => ref.invalidate(
                                      licenceCatalogueProvider,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    data:
                        (loaded) => SliverMainAxisGroup(
                          slivers: [
                            const SliverToBoxAdapter(child: _Note()),
                            for (final group in LicenceGroup.values)
                              if (loaded.groups[group]! case final items
                                  when items.isNotEmpty)
                                ..._groupSlivers(context, group, items),
                          ],
                        ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _groupSlivers(
    BuildContext context,
    LicenceGroup group,
    List<LicenceItem> items,
  ) {
    final metrics = context.tokens.metrics;

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(
            top: metrics.spacingLg,
            bottom: metrics.spacingSm,
          ),
          child: GlitchSectionTitle(licenceGroupTitle(context.t, group)),
        ),
      ),
      TvSettingsGroupSliver(
        itemCount: items.length,
        itemBuilder:
            (context, index) => TvSettingsRow(
              label: items[index].name,
              value: items[index].licence,
              trail: GlitchRowTrail.link,
              onSelect:
                  () => pushTvScreen<void>(
                    context,
                    (_) => _TvLicenceTextScreen(item: items[index]),
                  ),
            ),
      ),
    ];
  }
}

/// The line at the top of the list. A television has no browser to open the
/// source in, so its address is written out.
class _Note extends ConsumerWidget {
  const _Note();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.about.licences;
    final source = Uri.parse(ref.watch(licencesSourceUrlProvider));
    final address = '${source.host}/${source.pathSegments.take(2).join('/')}';

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          labels.note,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
        Text(
          address,
          style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
        ),
      ],
    );
  }
}

/// One licence's text (TV41): a block the D-pad holds, ↑ and ↓ scrolling it by
/// half its height, its end fading while the text goes on. ↑ from its top goes
/// to the way back.
class _TvLicenceTextScreen extends StatelessWidget {
  const _TvLicenceTextScreen({required this.item});

  final LicenceItem item;

  @override
  Widget build(BuildContext context) => TvScreen(
    backLabel: context.t.settings.about.licences.title,
    title: item.name,
    child: Padding(
      padding: EdgeInsets.all(
        TvLayout.focusRoom * context.tokens.metrics.scale,
      ),
      child: _LicenceTextBlock(item: item),
    ),
  );
}

class _LicenceTextBlock extends StatefulWidget {
  const _LicenceTextBlock({required this.item});

  final LicenceItem item;

  @override
  State<_LicenceTextBlock> createState() => _LicenceTextBlockState();
}

class _LicenceTextBlockState extends State<_LicenceTextBlock> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Whether the text has been scrolled to its end, so nothing is left to fade.
  bool get _atEnd =>
      _scroll.hasClients &&
      _scroll.position.hasContentDimensions &&
      _scroll.position.extentAfter == 0;

  KeyEventResult _onKeyEvent(KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction != TvDirection.up && direction != TvDirection.down) {
      return KeyEventResult.ignored;
    }
    if (!_scroll.hasClients) return KeyEventResult.ignored;
    final position = _scroll.position;
    final up = direction == TvDirection.up;
    // At the top ↑ is not taken, so it goes on to the way back.
    if (up && position.pixels <= position.minScrollExtent) {
      return KeyEventResult.ignored;
    }
    final step = position.viewportDimension / 2;
    final target = (position.pixels + (up ? -step : step)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : TvLayout.focusScroll,
      curve: TvLayout.focusScrollCurve,
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final radius = tokens.metrics.roundCard;

    return TvFocusBox(
      label: widget.item.name,
      radius: radius,
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      builder:
          (context, focused) => DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                children: [
                  CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.all(tokens.metrics.spacingSm),
                        sliver: LicenceTextSliver(texts: widget.item.texts),
                      ),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: TvLayout.shelfFade * tokens.metrics.scale,
                    child: IgnorePointer(
                      child: ListenableBuilder(
                        listenable: _scroll,
                        builder:
                            (context, _) => DecoratedBox(
                              decoration: BoxDecoration(
                                gradient:
                                    _atEnd
                                        ? null
                                        : LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            colors.surface2.withValues(
                                              alpha: 0,
                                            ),
                                            colors.surface2,
                                          ],
                                        ),
                              ),
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
