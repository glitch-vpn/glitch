// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_icon_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_modal.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';

/// Opens the routing app/process picker as a bottom sheet and calls [onSelected]
/// with the chosen entry. Single-select: a tap picks and closes.
///
/// A `showGeneralDialog` route rather than `showModalBottomSheet`: the sheet
/// paints its own full-screen blurred scrim, which the bottom-sheet barrier
/// cannot. The route's own animation drives the panel's slide (the sheet reads
/// it off its [ModalRoute]), so this only has to name the duration; the barrier
/// stays transparent because the scrim is the sheet's, and dismissal is the
/// sheet's scrim tap or the OS back.
Future<void> showAppPickerSheet(
  BuildContext context, {
  required RuleKind kind,
  required ValueChanged<PickableApp> onSelected,
}) => showGeneralDialog<void>(
  context: context,
  barrierColor: Colors.transparent,
  barrierDismissible: false,
  transitionDuration: AppPickerSheet.slideDuration,
  pageBuilder:
      (dialogContext, _, _) => AppPickerSheet(
        kind: kind,
        onSelected: (app) {
          onSelected(app);
          Navigator.of(dialogContext).pop();
        },
        onDismiss: () => Navigator.of(dialogContext).pop(),
      ),
);

/// The routing app/process picker: a bottom sheet over a blurred `overlay-inv`
/// scrim, pinned to the bottom edge and capped at [maxPanelExtent]. Dismissal
/// follows the shell: the desktop shells get the notched close cross, the phone
/// relies on the OS back gesture or a tap on the scrim.
class AppPickerSheet extends ConsumerWidget {
  const AppPickerSheet({
    required this.kind,
    required this.onSelected,
    required this.onDismiss,
    super.key,
  });

  /// The design caps the panel at 500 in both axes and pins it to the bottom.
  static const maxPanelExtent = 500.0;

  /// The design states no entrance duration for the sheet.
  static const slideDuration = Duration(milliseconds: 250);

  /// The height a picker row lays out to: `spacing-xs` of padding above and
  /// below a `label` line of 20, `spacing-2xs`, a `bodyS` line of 16, and the
  /// 1 bottom divider. The list area is pinned to [visibleRows] of these so a
  /// search that narrows the results never resizes the sheet; a viewport too
  /// short for that many rows clamps it down instead.
  static const rowHeight = 57.0;
  static const visibleRows = 5.5;

  static const rowIconSize = 24.0;
  static const headerIconSize = 24.0;
  static const searchIconSize = 18.0;
  static const searchMinHeight = 44.0;
  static const closeBox = 32.0;
  static const closeGlyph = 16.0;

  /// The design sets 10 between a row's icon and its text, and the same inside
  /// the search field — between `spacing-xs` and `spacing-sm`, with no token.
  static const rowGap = 10.0;

  final RuleKind kind;
  final ValueChanged<PickableApp> onSelected;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final labels = context.t.settings.routing;
    final state = ref.watch(appPickerControllerProvider);
    final showClose = context.shellMode.isDesktop;

    final panel = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxPanelExtent * scale,
        maxHeight: maxPanelExtent * scale,
      ),
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.metrics.roundSheet),
          ),
          side: BorderSide(color: colors.border, width: scale),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // `container-is` is an inner top shadow, which a BoxDecoration cannot
            // express; approximated as a one-pixel `divider` hairline just inside
            // the top edge.
            SizedBox(height: scale, child: ColoredBox(color: colors.divider)),
            Flexible(
              child: Padding(
                padding: EdgeInsets.all(tokens.metrics.spacingMd),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showClose) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GlitchIconButton(
                          icon: tokens.icons.close,
                          bordered: false,
                          size: closeBox,
                          iconSize: closeGlyph,
                          onPressed: onDismiss,
                        ),
                      ),
                      SizedBox(height: tokens.metrics.spacingLg),
                    ],
                    _Header(kind: kind),
                    SizedBox(height: tokens.metrics.spacingLg),
                    _SearchField(
                      hint: labels.appPicker.search,
                      onChanged:
                          (query) => ref
                              .read(appPickerControllerProvider.notifier)
                              .search(query),
                    ),
                    SizedBox(height: tokens.metrics.spacingSm),
                    // A fixed list area — not one that grows with the result
                    // count — so narrowing the search does not resize the sheet.
                    // The `Flexible` hands down the space the panel has left,
                    // which clamps the row count when the viewport is shorter
                    // than the ideal.
                    Flexible(
                      child: LayoutBuilder(
                        builder:
                            (context, constraints) => SizedBox(
                              height: math.min(
                                rowHeight * visibleRows * scale,
                                constraints.maxHeight,
                              ),
                              child: _Body(
                                state: state,
                                onSelected: onSelected,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // The route animates 0→1 on push and back on pop; the panel rides it up
    // from below and slides back down on dismiss, while the scrim behind it
    // stays put. A widget pumped outside a route (the goldens) reads a settled
    // animation, so the panel rests at its final position.
    final slide = (ModalRoute.of(context)?.animation ??
            const AlwaysStoppedAnimation<double>(1))
        .drive(
          Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOut)),
        );

    return GestureDetector(
      onTap: onDismiss,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: GlitchModal.scrimBlur * scale,
          sigmaY: GlitchModal.scrimBlur * scale,
        ),
        child: ColoredBox(
          color: colors.overlayInverse,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: SlideTransition(position: slide, child: panel),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.kind});

  final RuleKind kind;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing;
    final title =
        kind == RuleKind.app ? labels.selectApp : labels.selectProcess;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlyphSlot(
          icon: tokens.icons.selectApp,
          size: AppPickerSheet.headerIconSize,
          color: colors.fg,
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        Flexible(
          child: Text(
            title,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.title.copyWith(color: colors.fg),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Container(
      constraints: BoxConstraints(
        minHeight: AppPickerSheet.searchMinHeight * scale,
      ),
      padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingMd),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
        border: Border.all(color: colors.border, width: scale),
      ),
      child: Row(
        children: [
          GlyphSlot(
            icon: tokens.icons.search,
            size: AppPickerSheet.searchIconSize,
            color: colors.mutedFg,
          ),
          SizedBox(width: AppPickerSheet.rowGap * scale),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: tokens.typography.body.copyWith(color: colors.fg),
              cursorColor: colors.accentBlue,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: tokens.typography.body.copyWith(
                  color: colors.mutedFg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The picker's body per state: a spinner while loading, the failure worded when
/// unavailable, an empty note when the listing has no rows, and otherwise the
/// scrollable rows under the design's left rail.
class _Body extends StatelessWidget {
  const _Body({required this.state, required this.onSelected});

  final AppPickerState state;
  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.routing;

    return switch (state) {
      AppPickerLoading() => const _Centered(child: GlitchLoader()),
      AppPickerUnavailable(:final failure) => _Note(
        failure.localized(context.t),
      ),
      AppPickerReady(:final apps) when apps.isEmpty => _Note(
        labels.appPicker.empty,
      ),
      AppPickerReady(:final apps, :final icons) => _AppList(
        apps: apps,
        icons: icons,
        onSelected: onSelected,
      ),
    };
  }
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

class _AppList extends StatelessWidget {
  const _AppList({
    required this.apps,
    required this.icons,
    required this.onSelected,
  });

  final List<PickableApp> apps;
  final Map<String, Uint8List> icons;
  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.border, width: scale)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Flush rows: the design puts no gap between apps, only each row's
            // bottom divider against the container's left rail.
            for (final app in apps)
              _AppRow(
                app: app,
                icon: icons[app.iconKey],
                onTap: () => onSelected(app),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({required this.app, required this.icon, required this.onTap});

  final PickableApp app;
  final Uint8List? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.surface,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.horizontal(
              right: Radius.circular(tokens.metrics.roundCard),
            ),
            border: Border(
              bottom: BorderSide(color: colors.border, width: scale),
            ),
          ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        child: Row(
          children: [
            _AppIcon(bytes: icon),
            SizedBox(width: AppPickerSheet.rowGap * scale),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.label.copyWith(color: colors.fg),
                  ),
                  if (app.subtitle case final subtitle?) ...[
                    SizedBox(height: tokens.metrics.spacing2xs),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 24 circle before an app's name: its artwork when the icon bytes are in,
/// a neutral placeholder circle until then. Runtime bytes, not a font glyph, so
/// it is sized as drawn with no em correction.
class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final size = AppPickerSheet.rowIconSize * tokens.metrics.scale;

    if (bytes case final bytes?) {
      return ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.colors.surface3,
        shape: BoxShape.circle,
      ),
    );
  }
}
