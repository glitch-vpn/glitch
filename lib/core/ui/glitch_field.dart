// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// F2's five field types. `appInput`, `search` and `rename` are set in body;
/// `code` and `config` in code, placeholder included.
enum GlitchFieldType { appInput, search, rename, code, config }

/// What the caller knows about the value; the ring carries it, the words go on
/// the message line. `valid` turns the ring green for `config` and `code`
/// only: the other types keep their calm ring once filled. `search` has no
/// tone at all, since finding nothing is the list's empty state.
enum GlitchFieldTone { none, valid, warning, error }

/// The app's one text field (F2): five types, the tones, a compact search and
/// a config on one line.
///
/// Hover and focus are the field's own. The box is painted here, with the
/// [TextField] inside stripped to nothing: Material's outline border reserves
/// room for a label and fights a fixed height.
class GlitchField extends StatefulWidget {
  const GlitchField({
    required this.type,
    required this.controller,
    this.focusNode,
    this.placeholder,
    this.tone = GlitchFieldTone.none,
    this.message,
    this.messageLine = true,
    this.enabled = true,
    this.compact = false,
    this.singleLine = false,
    this.expands = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onCancelled,
    super.key,
  }) : assert(
         !compact || type == GlitchFieldType.search,
         'only the search has a compact size',
       ),
       assert(
         !singleLine || type == GlitchFieldType.config,
         'only a config has a one-line form',
       ),
       assert(
         type != GlitchFieldType.search || tone == GlitchFieldTone.none,
         'a search has no warning and no error',
       ),
       assert(
         !expands || (type == GlitchFieldType.config && !singleLine),
         'only a multi-line config fills its parent',
       );

  static const regularHeight = 32.0;
  static const searchHeight = 40.0;
  static const messageHeight = 16.0;
  static const iconSize = 16.0;
  static const actionZone = 24.0;
  static const actionIconSize = 12.0;
  static const caretHeight = 16.0;
  static const disabledOpacity = 0.4;

  /// A config, app-input and code field are 32 with one 20 line in them, which
  /// leaves 6 above and below: between `spacing-2xs` and `spacing-xs`, with no
  /// token of its own.
  static const textVerticalPadding = 6.0;

  static const focusRingOffset = 2.0;
  static const focusRingWidth = 2.0;

  final GlitchFieldType type;
  final TextEditingController controller;

  /// Owned by the field when null. A caller that commits on losing focus passes
  /// its own and listens to it.
  final FocusNode? focusNode;
  final String? placeholder;
  final GlitchFieldTone tone;

  /// The line under the field. One line, never wraps; the copy is written to
  /// the container's budget.
  final String? message;

  /// False where the field replaces a row's text in place, or where the caller
  /// has its own line under it. Always false for a search.
  final bool messageLine;
  final bool enabled;

  /// A search at 32, for a toolbar whose controls share one height.
  final bool compact;

  /// A config that stays on one line and shows what does not fit with an
  /// ellipsis, for a field in a row of one height.
  final bool singleLine;

  /// A multi-line config that takes its parent's height instead of growing a
  /// line at a time.
  final bool expands;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  /// Enter, and the rename's check.
  final ValueChanged<String>? onSubmitted;

  /// The rename's cross and Esc.
  final VoidCallback? onCancelled;

  @override
  State<GlitchField> createState() => _GlitchFieldState();
}

class _GlitchFieldState extends State<GlitchField> {
  FocusNode? _ownFocus;
  bool _hovered = false;
  bool _focused = false;

  /// A one-line config at rest is drawn as text, which can end in an ellipsis,
  /// where a [TextField] can only scroll. It becomes the editor on focus.
  bool _editing = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _searchLike => widget.type == GlitchFieldType.search;
  bool get _codeStyle =>
      widget.type == GlitchFieldType.code ||
      widget.type == GlitchFieldType.config;
  bool get _validates => _codeStyle;
  bool get _hasMessageLine => widget.messageLine && !_searchLike;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
    _focused = _focus.hasFocus;
    widget.controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(GlitchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocusChange);
      _focus.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChange);
      widget.controller.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _focused = _focus.hasFocus;
      if (!_focused) _editing = false;
    });
  }

  /// The search's clear appears with the first character.
  void _onTextChange() {
    if (_searchLike) setState(() {});
  }

  void _beginEditing() {
    if (!widget.enabled || _editing) return;
    widget.controller.selection = TextSelection.collapsed(
      offset: widget.controller.text.length,
    );
    setState(() => _editing = true);
  }

  void _clear() {
    widget.controller.clear();
    widget.onChanged?.call('');
  }

  /// The tone owns the ring; without one the ring follows the interaction,
  /// focus over hover.
  Color _ringColor(GlitchTokens tokens) {
    final colors = tokens.colors;
    final interactive = switch ((_focused, _hovered)) {
      (true, _) => colors.accentBlue,
      (_, true) => _searchLike ? colors.mutedFg : colors.fg,
      _ => _searchLike ? colors.border : colors.strongMuted,
    };
    if (_searchLike) return interactive;
    return switch (widget.tone) {
      GlitchFieldTone.error => colors.danger,
      GlitchFieldTone.warning => colors.accentYellow,
      GlitchFieldTone.valid when _validates => colors.accentGreen,
      _ => interactive,
    };
  }

  Color _messageColor(GlitchTokens tokens) {
    final colors = tokens.colors;
    return switch (widget.tone) {
      GlitchFieldTone.error => colors.danger,
      GlitchFieldTone.warning => colors.accentYellow,
      GlitchFieldTone.valid when _validates => colors.accentGreen,
      _ => colors.divider,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    final textStyle = (_codeStyle
            ? tokens.typography.code
            : tokens.typography.body)
        .copyWith(color: colors.fg);
    final radius = BorderRadius.circular(
      _searchLike ? metrics.roundCard : metrics.roundControl,
    );
    final height =
        _searchLike && !widget.compact
            ? GlitchField.searchHeight
            : GlitchField.regularHeight;
    final multiline =
        widget.type == GlitchFieldType.config && !widget.singleLine;
    final clearVisible =
        _searchLike && (_focused || widget.controller.text.isNotEmpty);

    final padding = switch (widget.type) {
      GlitchFieldType.search => EdgeInsets.only(
        left: metrics.spacingSm,
        right: clearVisible ? metrics.spacingXs : metrics.spacingSm,
      ),
      GlitchFieldType.rename => EdgeInsets.only(
        left: metrics.spacingSm,
        right: metrics.spacing2xs,
      ),
      _ => EdgeInsets.symmetric(
        horizontal: metrics.spacingSm,
        vertical: GlitchField.textVerticalPadding * scale,
      ),
    };

    Widget editor = _Editor(
      field: widget,
      focusNode: _focus,
      style: textStyle,
      multiline: multiline,
      resting: widget.singleLine && !_editing,
      autofocus: widget.autofocus || _editing,
      onBeginEditing: _beginEditing,
    );
    if (widget.type == GlitchFieldType.rename && widget.onCancelled != null) {
      editor = Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                widget.onCancelled!();
                return null;
              },
            ),
          },
          child: editor,
        ),
      );
    }

    final Widget content = switch (widget.type) {
      GlitchFieldType.search => Row(
        children: [
          GlyphSlot(
            icon: tokens.icons.search,
            size: GlitchField.iconSize,
            color: colors.fg,
          ),
          SizedBox(width: metrics.spacingXs),
          Expanded(child: editor),
          if (clearVisible) ...[
            SizedBox(width: metrics.spacing2xs),
            _FieldAction(
              icon: tokens.icons.close,
              color: colors.mutedFg,
              onPressed: widget.enabled ? _clear : null,
            ),
          ],
        ],
      ),
      GlitchFieldType.rename => Row(
        children: [
          Expanded(child: editor),
          _FieldAction(
            icon: tokens.icons.close,
            color: colors.mutedFg,
            onPressed: widget.onCancelled,
          ),
          SizedBox(width: metrics.spacing2xs),
          _FieldAction(
            icon: tokens.icons.check,
            color: colors.accentGreen,
            fill: colors.accentBgGreen,
            onPressed:
                widget.onSubmitted == null
                    ? null
                    : () => widget.onSubmitted!(widget.controller.text),
          ),
        ],
      ),
      _ => editor,
    };

    final box = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: widget.expands ? 0 : height * scale,
      ),
      child: Padding(
        padding: padding,
        child:
            multiline
                ? content
                : Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: content,
                ),
      ),
    );

    final ringReach =
        (GlitchField.focusRingOffset + GlitchField.focusRingWidth) * scale;

    // Hover is read off a MouseRegion rather than an InkWell: the field has
    // no tap target of its own, the TextField owns the pointer, and hover moves
    // the ring rather than a fill (`docs/code-style.md` §1.4).
    final field = TextFieldTapRegion(
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor:
            widget.enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
        child: Opacity(
          opacity: widget.enabled ? 1 : GlitchField.disabledOpacity,
          child: Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: GlitchSurface.stateDuration,
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: _searchLike ? colors.surface2 : colors.bg,
                  borderRadius: radius,
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: _ringColor(tokens), width: scale),
                ),
                child: box,
              ),
              Positioned(
                top: -ringReach,
                left: -ringReach,
                right: -ringReach,
                bottom: -ringReach,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: GlitchSurface.stateDuration,
                    curve: Curves.easeOut,
                    opacity: _focused && widget.enabled ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          radius.topLeft.x + ringReach,
                        ),
                        border: Border.all(
                          color: colors.accentBlue,
                          width: GlitchField.focusRingWidth * scale,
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

    return Material(
      type: MaterialType.transparency,
      child:
          _hasMessageLine
              ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field,
                  SizedBox(height: metrics.spacing2xs),
                  SizedBox(
                    height: GlitchField.messageHeight * scale,
                    child: Text(
                      widget.message ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.bodyS.copyWith(
                        color: _messageColor(tokens),
                      ),
                    ),
                  ),
                ],
              )
              : field,
    );
  }
}

/// The text inside the box. A one-line config at rest is drawn as text, which
/// can end in an ellipsis, where a [TextField] can only scroll.
class _Editor extends StatelessWidget {
  const _Editor({
    required this.field,
    required this.focusNode,
    required this.style,
    required this.multiline,
    required this.resting,
    required this.autofocus,
    required this.onBeginEditing,
  });

  final GlitchField field;
  final FocusNode focusNode;
  final TextStyle style;
  final bool multiline;
  final bool resting;
  final bool autofocus;
  final VoidCallback onBeginEditing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hintStyle = style.copyWith(
      color: colors.mutedFg,
      overflow: multiline ? null : TextOverflow.ellipsis,
    );

    if (resting) {
      final empty = field.controller.text.isEmpty;
      return Focus(
        canRequestFocus: field.enabled,
        onFocusChange: (focused) {
          if (focused) onBeginEditing();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onBeginEditing,
          child: Text(
            empty ? (field.placeholder ?? '') : field.controller.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: empty ? hintStyle : style,
          ),
        ),
      );
    }

    final sensitive =
        field.type != GlitchFieldType.search &&
        field.type != GlitchFieldType.rename;

    return TextField(
      controller: field.controller,
      focusNode: focusNode,
      enabled: field.enabled,
      autofocus: autofocus,
      style: style,
      cursorColor: colors.accentBlue,
      cursorWidth: tokens.metrics.scale,
      cursorHeight: GlitchField.caretHeight * tokens.metrics.scale,
      minLines: multiline && !field.expands ? 1 : null,
      maxLines: multiline ? null : 1,
      expands: field.expands,
      textAlignVertical: field.expands ? TextAlignVertical.top : null,
      keyboardType: field.keyboardType,
      textInputAction: field.textInputAction,
      // What is typed into a paste field is a UUID or a private key, which the
      // defaults hand to the platform keyboard's personalised dictionary.
      enableIMEPersonalizedLearning: !sensitive,
      autocorrect: !sensitive,
      enableSuggestions: !sensitive,
      onChanged: field.onChanged,
      onSubmitted: field.onSubmitted,
      onTapOutside: (_) => focusNode.unfocus(),
      decoration: InputDecoration.collapsed(
        hintText: field.placeholder,
        hintStyle: hintStyle,
        hintMaxLines: multiline ? null : 1,
      ),
    );
  }
}

/// A search's clear, a rename's cross and check. It never takes focus, so a
/// rename that commits on losing focus is not committed by the tap on its own
/// cross, and the check keeps a fill of its own, which an unbordered
/// `GlitchIconButton` cannot take.
class _FieldAction extends StatelessWidget {
  const _FieldAction({
    required this.icon,
    required this.color,
    required this.onPressed,
    this.fill,
  });

  final IconData icon;
  final Color color;
  final Color? fill;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final zone = GlitchField.actionZone * tokens.metrics.scale;

    return SizedBox(
      width: zone,
      height: zone,
      child: Material(
        color: fill ?? Colors.transparent,
        borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          canRequestFocus: false,
          onTap: onPressed,
          child: Center(
            child: GlyphSlot(
              icon: icon,
              size: GlitchField.actionIconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
