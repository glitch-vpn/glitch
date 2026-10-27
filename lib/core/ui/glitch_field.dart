// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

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
/// Hover is the field's own. The box is painted here, with the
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
    this.minLines,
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
         minLines == null || (type == GlitchFieldType.config && !singleLine),
         'only a multi-line config has a minimum of lines',
       );

  static const regularHeight = 32.0;
  static const searchHeight = 40.0;
  static const messageHeight = 16.0;
  static const iconSize = 16.0;
  static const actionZone = 24.0;
  static const actionIconSize = 12.0;
  static const caretHeight = 16.0;

  /// A config, app-input and code field are 32 with one 20 line in them, which
  /// leaves 6 above and below: between `spacing-2xs` and `spacing-xs`, with no
  /// token of its own.
  static const textVerticalPadding = 6.0;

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

  /// The lines a multi-line config holds when empty, so a placeholder of that
  /// many lines shows whole. The field still grows a line at a time past it.
  final int? minLines;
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

  /// Keeps the editor's element alive when the message line wraps or unwraps
  /// the box: a replaced [TextField] loses its focus and the open keyboard.
  final _boxKey = GlobalKey();

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _isSearch => widget.type == GlitchFieldType.search;
  bool get _codeStyle =>
      widget.type == GlitchFieldType.code ||
      widget.type == GlitchFieldType.config;
  bool get _validates => _codeStyle;
  bool get _hasMessageLine => widget.messageLine && !_isSearch;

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
    setState(() => _focused = _focus.hasFocus);
  }

  /// The search's clear appears with the first character, and a one-line
  /// config at rest draws its text itself.
  void _onTextChange() {
    if (_isSearch || widget.singleLine) setState(() {});
  }

  void _clear() {
    widget.controller.clear();
    widget.onChanged?.call('');
  }

  /// The tone owns the ring; without one the ring follows the interaction,
  /// keyboard focus over hover. Focus without the keyboard shows the caret
  /// only.
  Color _ringColor(GlitchTokens tokens, {required bool keyboardFocused}) {
    final colors = tokens.colors;
    final interactive = switch ((keyboardFocused, _hovered && widget.enabled)) {
      (true, _) => colors.accentBlue,
      (_, true) => _isSearch ? colors.mutedFg : colors.fg,
      _ => _isSearch ? colors.border : colors.strongMuted,
    };
    if (_isSearch) return interactive;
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
      _isSearch ? metrics.roundCard : metrics.roundControl,
    );
    final height =
        _isSearch && !widget.compact
            ? GlitchField.searchHeight
            : GlitchField.regularHeight;
    final multiline =
        widget.type == GlitchFieldType.config && !widget.singleLine;
    final clearVisible = _isSearch && widget.controller.text.isNotEmpty;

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
      resting: widget.singleLine && !_focused,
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
          SizedBox(width: metrics.spacingXs),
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
      constraints: BoxConstraints(minHeight: height * scale),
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

    final ringReach = GlitchFocusRing.reach(scale);

    // Hover is read off a MouseRegion rather than an InkWell: the field has
    // no tap target of its own, the TextField owns the pointer, and hover moves
    // the ring rather than a fill (`docs/code-style.md` §1.4).
    final field = TextFieldTapRegion(
      key: _boxKey,
      child: GlitchKeyboardFocus(
        builder:
            (context, keyboardFocused) => MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              cursor:
                  widget.enabled
                      ? SystemMouseCursors.text
                      : SystemMouseCursors.basic,
              child: Opacity(
                opacity: widget.enabled ? 1 : GlitchMetrics.disabledOpacity,
                child: Stack(
                  fit: StackFit.passthrough,
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: GlitchMotion.stateDuration,
                      curve: GlitchMotion.stateCurve,
                      decoration: BoxDecoration(
                        color: _isSearch ? colors.surface2 : colors.bg,
                        borderRadius: radius,
                      ),
                      foregroundDecoration: BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(
                          color: _ringColor(
                            tokens,
                            keyboardFocused: keyboardFocused,
                          ),
                          width: scale,
                        ),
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
                          duration: GlitchMotion.stateDuration,
                          curve: GlitchMotion.stateCurve,
                          opacity: keyboardFocused && widget.enabled ? 1 : 0,
                          child: GlitchFocusRing(radius: radius.topLeft.x),
                        ),
                      ),
                    ),
                  ],
                ),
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

/// A `config` field holding a value the user cannot change — a provider's
/// address or rules — which F2 draws as its disabled state.
class GlitchReadOnlyField extends StatefulWidget {
  const GlitchReadOnlyField({
    required this.text,
    this.singleLine = false,
    super.key,
  });

  final String text;
  final bool singleLine;

  @override
  State<GlitchReadOnlyField> createState() => _GlitchReadOnlyFieldState();
}

class _GlitchReadOnlyFieldState extends State<GlitchReadOnlyField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(GlitchReadOnlyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlitchField(
      type: GlitchFieldType.config,
      controller: _controller,
      enabled: false,
      singleLine: widget.singleLine,
      messageLine: false,
    );
  }
}

/// The text inside the box. A one-line config at rest is the editor with its
/// text hidden and the text drawn over it, which can end in an ellipsis where a
/// [TextField] can only scroll. The editor stays in the tree, so the focus
/// node, Tab and a tap reach it as they reach any field.
class _Editor extends StatelessWidget {
  const _Editor({
    required this.field,
    required this.focusNode,
    required this.style,
    required this.multiline,
    required this.resting,
  });

  final GlitchField field;
  final FocusNode focusNode;
  final TextStyle style;
  final bool multiline;
  final bool resting;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hintStyle = style.copyWith(
      color: colors.mutedFg,
      overflow: multiline ? null : TextOverflow.ellipsis,
    );
    final drawsText = resting && field.controller.text.isNotEmpty;

    final sensitive =
        field.type != GlitchFieldType.search &&
        field.type != GlitchFieldType.rename;

    final editor = TextField(
      controller: field.controller,
      focusNode: focusNode,
      enabled: field.enabled,
      autofocus: field.autofocus,
      style: drawsText ? style.copyWith(color: Colors.transparent) : style,
      cursorColor: colors.accentBlue,
      cursorWidth: tokens.metrics.scale,
      cursorHeight: GlitchField.caretHeight * tokens.metrics.scale,
      minLines: multiline ? field.minLines ?? 1 : null,
      maxLines: multiline ? null : 1,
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
      // Dense as well as collapsed: the decorator's intrinsic height floors
      // at 48 otherwise, which stretches a field in an `IntrinsicHeight` row.
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: field.placeholder,
        hintStyle: hintStyle,
        hintMaxLines: multiline ? null : 1,
      ),
    );
    if (!drawsText) return editor;

    return Stack(
      children: [
        editor,
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                field.controller.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ),
        ),
      ],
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
