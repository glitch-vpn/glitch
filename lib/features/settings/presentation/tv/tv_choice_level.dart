// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/repositories/repository_failure.dart';
import '../../application/settings_section.dart';
import 'tv_choice_row.dart';

/// The settings whose choice opens in place in the main column (K35).
enum TvSettingsChoice {
  language(SettingsSection.interface),
  theme(SettingsSection.interface),
  connectLook(SettingsSection.interface),
  tlsFingerprint(SettingsSection.connection),
  routingMode(SettingsSection.routing),
  dnsServer(SettingsSection.routing);

  const TvSettingsChoice(this.section);

  /// The section whose row opens it, and whose name the level shows above its
  /// title.
  final SettingsSection section;
}

/// What the main column gives the rows and the levels it opens.
class TvChoiceController {
  TvChoiceController({
    required this.open,
    required this.close,
    required this.rowNode,
  });

  final void Function(TvSettingsChoice choice) open;

  /// Closes the level and puts the D-pad back on the row that opened it. The
  /// future completes once the row holds the focus.
  ///
  /// [routingWrite] is the result of a routing setting the pick wrote. It is
  /// reported from the main column, which outlives the level, once the row
  /// holds the focus, so the toast's fall-back lands on the row.
  final Future<void> Function({
    Result<Object?, RepositoryFailure>? routingWrite,
  })
  close;

  /// The node of the row that opens [choice], which the level returns to.
  final FocusNode Function(TvSettingsChoice choice) rowNode;
}

class TvChoiceHost extends InheritedWidget {
  const TvChoiceHost({
    required this.controller,
    required super.child,
    super.key,
  });

  final TvChoiceController controller;

  static TvChoiceController of(BuildContext context) {
    final host = context.dependOnInheritedWidgetOfExactType<TvChoiceHost>();
    assert(host != null, 'a TvChoiceHost is above every TV settings level');
    return host!.controller;
  }

  @override
  bool updateShouldNotify(TvChoiceHost oldWidget) => false;
}

/// One value a level offers: K16's choice row.
class TvChoiceOption {
  const TvChoiceOption({
    required this.label,
    required this.selected,
    required this.onSelect,
    this.lead,
    this.hint,
    this.description,
    this.enabled = true,
    this.focused = false,
    this.switchedOn,
    this.setApart = false,
  });

  final String label;
  final bool selected;
  final FutureOr<void> Function() onSelect;
  final Widget? lead;
  final String? hint;
  final String? description;
  final bool enabled;

  /// The option the level opens on; the one in force when none says so.
  final bool focused;

  /// Set on an option that is a switch rather than one of several values: the
  /// row draws the switch, and the level stays open on OK.
  final bool? switchedOn;

  /// The group's gap (`spacing-lg`) follows the option, where the options after
  /// it are a block of their own.
  final bool setApart;
}

/// A choice opened in place (K35): the section's name in `body-s` over the
/// setting's title, then the options as K16's rows in a plain list, the radio
/// alone marking the one in force. The level opens with the D-pad on the option
/// in force. A list longer than the column runs under its foot into a fade and
/// scrolls with the D-pad.
class TvChoiceLevel extends StatefulWidget {
  const TvChoiceLevel({
    required this.above,
    required this.title,
    required this.options,
    super.key,
  });

  final String above;
  final String title;
  final List<TvChoiceOption> options;

  @override
  State<TvChoiceLevel> createState() => _TvChoiceLevelState();
}

class _TvChoiceLevelState extends State<TvChoiceLevel> {
  final _scroll = ScrollController();
  final _nodes = <FocusNode>[];

  @override
  void initState() {
    super.initState();
    _syncNodes();
    // Not `autofocus`: a scope that already holds focus, as the row that opened
    // this level did, would keep it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final options = widget.options;
      final opening = options.indexWhere((option) => option.focused);
      final inForce = options.indexWhere((option) => option.selected);
      _nodes[opening >= 0 ? opening : (inForce >= 0 ? inForce : 0)]
          .requestFocus();
    });
  }

  @override
  void didUpdateWidget(TvChoiceLevel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
  }

  void _syncNodes() {
    while (_nodes.length < widget.options.length) {
      _nodes.add(FocusNode());
    }
    while (_nodes.length > widget.options.length) {
      _nodes.removeLast().dispose();
    }
    for (final (index, option) in widget.options.indexed) {
      _nodes[index].debugLabel = option.label;
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final clearBelow = TvLayout.lazyClearBelow * metrics.scale;

    return TvSettingsLevel(
      above: widget.above,
      title: widget.title,
      scroll: _scroll,
      child: TvList(
        children: [
          for (final (index, option) in widget.options.indexed) ...[
            if (option.switchedOn case final switchedOn?)
              TvSettingsRow(
                label: option.label,
                control: GlitchRowToggle(value: switchedOn),
                enabled: option.enabled,
                clearBelow: clearBelow,
                focusNode: _nodes[index],
                onSelect: () => unawaited(Future.sync(option.onSelect)),
              )
            else
              TvChoiceRow(
                label: option.label,
                selected: option.selected,
                lead: option.lead,
                hint: option.hint,
                description: option.description,
                enabled: option.enabled,
                clearBelow: clearBelow,
                focusNode: _nodes[index],
                onSelect: () => unawaited(Future.sync(option.onSelect)),
              ),
            if (option.setApart)
              SizedBox(height: metrics.spacingLg - 2 * metrics.spacing2xs),
          ],
        ],
      ),
    );
  }
}

/// A level in the settings column, with a heading above its scrolling rows.
class TvSettingsLevel extends StatelessWidget {
  const TvSettingsLevel({
    required this.above,
    required this.title,
    required this.scroll,
    required this.child,
    super.key,
  });

  final String above;
  final String title;
  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final room = TvLayout.focusRoom * metrics.scale;
    final clearBelow = TvLayout.lazyClearBelow * metrics.scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TvLayout.bandGap * metrics.scale,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: metrics.spacing2xs,
          children: [
            Text(
              above,
              style: tokens.typography.bodyS.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
            Text(
              title,
              style: tokens.typography.display.copyWith(
                color: tokens.colors.fg,
              ),
            ),
          ],
        ),
        Expanded(
          child: TvFocusRoom.fading(
            scroll: scroll,
            child: SingleChildScrollView(
              controller: scroll,
              padding: EdgeInsets.all(room).copyWith(bottom: clearBelow),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}
