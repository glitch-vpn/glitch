// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/list_edit_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/check_addresses.dart';
import '../../../i18n/translations.g.dart';
import 'diagnostics_provider_step.dart'
    show RemoteFieldTarget, RemoteFocusTarget;

/// K26's «Check addresses»: a section with no card, collapsed until opened. The
/// list is the stored one; every change is written through at once.
class CheckAddressesSection extends ConsumerStatefulWidget {
  const CheckAddressesSection({this.focusTarget, this.fieldTarget, super.key});

  /// Makes the head and the buttons focus targets for a remote, which also has
  /// no long press to start editing: the remove buttons then stand beside the
  /// fields, as on the desktop.
  final RemoteFocusTarget? focusTarget;

  /// Makes each field a stop a remote passes without raising a keyboard.
  final RemoteFieldTarget? fieldTarget;

  @override
  ConsumerState<CheckAddressesSection> createState() =>
      _CheckAddressesSectionState();
}

class _CheckAddressesSectionState extends ConsumerState<CheckAddressesSection> {
  /// The height of the section's head row, and the box its chevron sits in.
  static const _headExtent = 32.0;

  bool _expanded = false;
  bool _editing = false;

  void _toggle() => setState(() {
    _expanded = !_expanded;
    _editing = false;
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final stored = ref.watch(preferencesProvider).value?.checkAddresses;
    final remote = widget.focusTarget != null;
    final phone = !context.shellMode.isDesktop && !remote;

    Widget head() => SizedBox(
      height: _headExtent * metrics.scale,
      child: Row(
        spacing: metrics.spacingXs,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              expanded: _expanded,
              child: GlitchTapTarget(
                onTap: _toggle,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GlitchSectionTitle(
                    context.t.diagnostics.checkAddresses,
                  ),
                ),
              ),
            ),
          ),
          if (phone && _expanded && stored != null)
            ListEditButton(
              editing: _editing,
              editLabel: context.t.common.edit,
              doneLabel: context.t.common.done,
              onPressed: () => setState(() => _editing = !_editing),
            ),
          GlitchTapTarget(
            onTap: _toggle,
            child: GlyphSlot(
              icon:
                  _expanded ? tokens.icons.chevronUp : tokens.icons.chevronDown,
              size: GlitchMetrics.chevronGlyphSize,
              box: _headExtent,
              color: tokens.colors.mutedFg,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        widget.focusTarget?.call(
              label: context.t.diagnostics.checkAddresses,
              radius: metrics.roundControl,
              onSelect: _toggle,
              builder: (focused) => head(),
            ) ??
            head(),
        if (_expanded && stored != null)
          _AddressEditor(
            stored: stored,
            editing: _editing,
            removeBesideField: remote,
            focusTarget: widget.focusTarget,
            fieldTarget: widget.fieldTarget,
          ),
      ],
    );
  }
}

/// One address of the list. [saved] is what the stored list holds for the row,
/// null for a row that has none yet; the field may hold more than that while it
/// is being typed.
class _Address {
  _Address(this.saved) : controller = TextEditingController(text: saved);

  final TextEditingController controller;

  /// The stops a remote stands on in the row: its field and its remove button.
  final stop = FocusNode();
  final removeStop = FocusNode();
  String? saved;
  bool invalid = false;

  /// The nodes outlive the call: the row's widgets are still mounted until the
  /// next frame.
  void dispose() {
    controller.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      stop.dispose();
      removeStop.dispose();
    });
  }
}

/// The fields and «Add address». It takes the stored list once and keeps its
/// own rows from then on, so a row being typed in is not rebuilt under the
/// cursor by the write that follows each change.
class _AddressEditor extends ConsumerStatefulWidget {
  const _AddressEditor({
    required this.stored,
    required this.editing,
    required this.removeBesideField,
    this.focusTarget,
    this.fieldTarget,
  });

  final List<String> stored;
  final bool editing;
  final bool removeBesideField;
  final RemoteFocusTarget? focusTarget;
  final RemoteFieldTarget? fieldTarget;

  @override
  ConsumerState<_AddressEditor> createState() => _AddressEditorState();
}

class _AddressEditorState extends ConsumerState<_AddressEditor> {
  late final List<_Address> _rows = [
    for (final address in widget.stored) _Address(address),
  ];

  /// The «Add address» stop, where the focus lands once the last row is gone.
  final _addStop = FocusNode();

  /// Rows the remote just added, which open ready for text; a row is taken out
  /// when its field is first built.
  final _freshlyAddedRows = <_Address>{};

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    _addStop.dispose();
    super.dispose();
  }

  /// The rows the store holds, in their order.
  List<String> get _savedAddresses => [
    for (final row in _rows)
      if (row.saved != null) row.saved!,
  ];

  Future<void> _write() async {
    final result = await ref
        .read(settingsRepositoryProvider)
        .setCheckAddresses(_savedAddresses);
    if (mounted) repositoryFailureReporter(context)(result);
  }

  /// Takes what the field holds when the user leaves it or submits it: a valid
  /// address is saved, an empty one drops its row, and anything else stays in
  /// the field marked and unsaved. Submitting also unfocuses the field, so the
  /// same edit arrives twice; a row the first call dropped is not committed
  /// again.
  void _commit(_Address row) {
    if (!_rows.contains(row)) return;
    final text = row.controller.text.trim();
    if (text == (row.saved ?? '') && text.isNotEmpty) return;

    if (text.isEmpty) {
      final hadSaved = row.saved != null;
      _moveFocusOff(row);
      setState(() => _rows.remove(row));
      row.dispose();
      if (hadSaved) _write();
      return;
    }
    if (!isValidCheckAddress(text)) {
      setState(() => row.invalid = true);
      return;
    }
    if (_rows.any((other) => other != row && other.saved == text)) {
      _moveFocusOff(row);
      setState(() => _rows.remove(row));
      row.dispose();
      _write();
      return;
    }
    setState(() {
      row.invalid = false;
      row.saved = text;
      row.controller.text = text;
    });
    _write();
  }

  /// A remote standing on a row about to go keeps its place: the focus moves
  /// to the next row, or to «Add address» after the last.
  void _moveFocusOff(_Address row) {
    if (!row.stop.hasPrimaryFocus && !row.removeStop.hasPrimaryFocus) return;
    final index = _rows.indexOf(row);
    (index + 1 < _rows.length ? _rows[index + 1].stop : _addStop)
        .requestFocus();
  }

  void _add() => setState(() {
    final row = _Address(null);
    _rows.add(row);
    if (widget.fieldTarget != null) _freshlyAddedRows.add(row);
  });

  void _remove(_Address row) {
    final index = _rows.indexOf(row);
    final address = row.saved;
    _moveFocusOff(row);
    setState(() => _rows.remove(row));
    row.dispose();
    if (address == null) return;

    _write();
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.success,
      message: context.t.diagnostics.addressRemoved,
      actionLabel: context.t.common.undo,
      onAction: () => _restore(index, address),
    );
  }

  /// Puts a removed address back where it stood, unless the list has filled up
  /// or gained the address again since.
  void _restore(int index, String address) {
    if (!mounted ||
        _rows.length >= maxCheckAddresses ||
        _rows.any((row) => row.saved == address)) {
      return;
    }
    setState(
      () => _rows.insert(index.clamp(0, _rows.length), _Address(address)),
    );
    _write();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final removeBesideField =
        context.shellMode.isDesktop || widget.removeBesideField;
    final labels = context.t;

    Widget? remover(_Address row) {
      if (removeBesideField) {
        Widget button() => GlitchButton.icon(
          icon: tokens.icons.delete,
          semanticLabel: labels.common.delete,
          onPressed: () => _remove(row),
        );

        return widget.focusTarget?.call(
              label: labels.common.delete,
              radius: metrics.roundControl,
              onSelect: () => _remove(row),
              focusNode: row.removeStop..debugLabel = labels.common.delete,
              builder: (focused) => button(),
            ) ??
            button();
      }
      if (widget.editing) {
        return GlitchButton.dismiss(
          icon: tokens.icons.close,
          semanticLabel: labels.common.delete,
          onPressed: () => _remove(row),
        );
      }
      return null;
    }

    final addButton = GlitchButton.link(
      label: labels.diagnostics.addAddress,
      icon: tokens.icons.add,
      onPressed: _rows.length >= maxCheckAddresses ? null : _add,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacing2xs,
          children: [
            for (final row in _rows)
              Row(
                key: ObjectKey(row),
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: metrics.spacingXs,
                children: [
                  Expanded(
                    child: _AddressField(
                      row: row,
                      fieldTarget: widget.fieldTarget,
                      startTyping: _freshlyAddedRows.remove(row),
                      onCommit: () => _commit(row),
                      onEdited: () {
                        if (row.invalid) setState(() => row.invalid = false);
                      },
                    ),
                  ),
                  if (remover(row) case final button?)
                    SizedBox(
                      height: GlitchField.regularHeight * metrics.scale,
                      child: Center(child: button),
                    ),
                ],
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child:
              widget.focusTarget?.call(
                label: labels.diagnostics.addAddress,
                radius: metrics.roundControl,
                onSelect: _rows.length >= maxCheckAddresses ? null : _add,
                focusNode: _addStop..debugLabel = labels.diagnostics.addAddress,
                builder: (focused) => addButton,
              ) ??
              addButton,
        ),
      ],
    );
  }
}

/// The field of an [_Address], saved when the focus leaves it. A remote reaches
/// it through [RemoteFieldTarget], whose Done ends typing and so leaves it.
class _AddressField extends StatelessWidget {
  const _AddressField({
    required this.row,
    required this.fieldTarget,
    required this.startTyping,
    required this.onCommit,
    required this.onEdited,
  });

  final _Address row;
  final RemoteFieldTarget? fieldTarget;
  final bool startTyping;
  final VoidCallback onCommit;
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) {
    final labels = context.t;

    Widget field({FocusNode? focusNode, VoidCallback? endTyping}) => Focus(
      onFocusChange: (focused) {
        if (!focused) onCommit();
      },
      child: GlitchField(
        type: GlitchFieldType.config,
        controller: row.controller,
        focusNode: focusNode,
        messageLine: endTyping == null || row.invalid,
        singleValue: true,
        keyboardType: TextInputType.url,
        tone: row.invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
        message: row.invalid ? labels.url.schemeUnsupported : null,
        onChanged: (_) => onEdited(),
        onSubmitted: (_) => endTyping == null ? onCommit() : endTyping(),
      ),
    );

    final target = fieldTarget;
    if (target == null) return field();

    return target(
      label: row.saved,
      stopNode: row.stop..debugLabel = row.saved ?? 'new check address',
      radius: context.tokens.metrics.roundControl,
      startTyping: startTyping,
      builder:
          (fieldNode, endTyping) =>
              field(focusNode: fieldNode, endTyping: endTyping),
    );
  }
}
