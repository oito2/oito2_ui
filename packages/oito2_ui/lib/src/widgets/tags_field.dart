// Copyright (C) 2026  OITO2
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'dart:math' as math;

import '../theme/extensions/shape_theme.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../collections/list_collection.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'form.dart';
import 'options_view.dart';
import 'touch_target.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// The look of the tags of an [Oito2TagsField].
enum Oito2TagsFieldStyle {
  /// Tags filled with the secondary container color.
  filled,

  /// Tags on a neutral fill with medium-weight text; the focused tag takes
  /// a faint accent fill and accent text.
  subtle,
}

/// A field of tags shown as chips, with a text input after them.
///
/// Enter or a [delimiters] character adds the typed text, trimmed, as a
/// tag; a pasted list is split on the delimiters. A tag is refused when it
/// is empty, repeated (unless [allowDuplicates]), past [maxTags] or
/// rejected by [tagValidator]. A typed tag that is refused stays in the input
/// to be fixed; the refused tags of a pasted list are dropped.
///
/// Backspace in the empty input, or the start arrow with the caret at the
/// start of the input, moves to the last tag; the arrow keys move between
/// tags, and Backspace or Delete removes the
/// focused one. With [suggestions], matching items not yet added show
/// below the input as it is typed. With [clearable], a button at the end
/// removes every tag at once.
///
/// The error of [validator] or [required] shows under the field after
/// it loses focus, or at once after its [Oito2Form] found errors. In a
/// form, resetting it calls [onChanged] with the clean tags.
class Oito2TagsField extends StatefulWidget {
  /// Creates a tags field.
  const Oito2TagsField({
    super.key,
    this.participatesInForm = true,
    required this.tags,
    required this.onChanged,
    this.delimiters = const [','],
    this.maxTags,
    this.tagValidator,
    this.allowDuplicates = false,
    this.labelText,
    this.hintText,
    this.suggestions,
    this.focusNode,
    this.style = Oito2TagsFieldStyle.filled,
    this.clearable = false,
    this.validator,
    this.required = false,
  });

  /// The tags, in order.
  final List<String> tags;

  /// Called with the new tag list after tags are added or removed; the
  /// field is read-only when null.
  final ValueChanged<List<String>>? onChanged;

  /// The strings that end a tag while typing or pasting; when empty, only
  /// Enter adds a tag.
  final List<String> delimiters;

  /// The largest number of tags; once reached, the input turns read-only.
  /// Unlimited when null.
  final int? maxTags;

  /// Decides whether a trimmed, non-empty tag is accepted; every such tag
  /// is accepted when null.
  final bool Function(String tag)? tagValidator;

  /// Whether the same tag can be added twice.
  final bool allowDuplicates;

  /// The field label, shown above the field by [Oito2FieldLabel].
  final String? labelText;

  /// The hint shown in the input while there are no tags.
  final String? hintText;

  /// The tags offered below the input while typing, excluding the tags
  /// already added; no suggestions are shown when null.
  final Oito2ListCollection<String>? suggestions;

  /// The focus node of the text input; one is created when null.
  final FocusNode? focusNode;

  /// The look of the tags.
  final Oito2TagsFieldStyle style;

  /// Whether a button at the end of the field removes every tag while the
  /// field is editable and has tags.
  final bool clearable;

  /// Checks the whole tag list and returns an error message, or null to
  /// accept it; unlike [tagValidator], it doesn't refuse single tags.
  final String? Function(List<String> tags)? validator;

  /// Whether a field without tags shows the localized "This field is
  /// required" error.
  final bool required;

  /// Whether the field registers with the closest [Oito2Form], taking
  /// part in its validation, error summary and dirty state; true by
  /// default. When false, the field shows its own errors as outside a
  /// form.
  final bool participatesInForm;

  @override
  State<Oito2TagsField> createState() => _Oito2TagsFieldState();
}

/// The height of one row of tags and of the text input.
const double _rowHeight = 24;

class _Oito2TagsFieldState extends State<Oito2TagsField>
    with OwnedFocusNodeMixin, Oito2FormFieldMixin {
  final _controller = TextEditingController();
  final List<FocusNode> _tagNodes = [];
  bool _hasFocus = false;

  /// Whether the pointer is over the field.
  bool _hovered = false;

  /// Whether the validation error shows, once the field lost focus.
  bool _showError = false;

  /// The tags while the field has no unsaved changes.
  late List<String> _cleanTags;

  @override
  bool get participatesInForm => widget.participatesInForm;

  @override
  String? get formFieldLabel => widget.labelText;

  @override
  FocusNode get formFieldFocusNode => _input;

  @override
  String? get formFieldError {
    if (widget.required && widget.tags.isEmpty) {
      return Oito2Localizations.of(context).fieldRequired;
    }
    return widget.validator?.call(widget.tags);
  }

  @override
  bool get isFormFieldDirty => !listEquals(widget.tags, _cleanTags);

  @override
  void showFormFieldError() {
    if (mounted) setState(() => _showError = true);
  }

  @override
  void markFormFieldClean() => _cleanTags = [...widget.tags];

  @override
  void resetFormField() {
    setState(() => _showError = false);
    if (isFormFieldDirty) widget.onChanged?.call([..._cleanTags]);
  }

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  FocusNode get _input => effectiveFocusNode;

  bool get _enabled => widget.onChanged != null;

  bool get _full =>
      widget.maxTags != null && widget.tags.length >= widget.maxTags!;

  @override
  void dispose() {
    for (final node in _tagNodes) {
      node.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _cleanTags = [...widget.tags];
    _syncNodes();
  }

  @override
  void didUpdateWidget(Oito2TagsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
    if (!listEquals(oldWidget.tags, widget.tags)) notifyFormFieldChanged();
  }

  /// Keeps one focus node per tag. Removed nodes are disposed after the
  /// frame, once the chips that used them are gone.
  void _syncNodes() {
    while (_tagNodes.length < widget.tags.length) {
      _tagNodes.add(FocusNode(debugLabel: 'Oito2TagsField tag'));
    }
    final removed = <FocusNode>[];
    while (_tagNodes.length > widget.tags.length) {
      removed.add(_tagNodes.removeLast());
    }
    if (removed.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in removed) {
        node.dispose();
      }
    });
  }

  /// Whether [tag] can be appended to [tags] under the field's rules.
  bool _accepts(String tag, List<String> tags) =>
      tag.isNotEmpty &&
      (widget.allowDuplicates || !tags.contains(tag)) &&
      (widget.maxTags == null || tags.length < widget.maxTags!) &&
      (widget.tagValidator?.call(tag) ?? true);

  /// Adds the accepted tags of [raw] and returns the refused texts, which
  /// stay in the field.
  List<String> _add(Iterable<String> raw) {
    if (!_enabled) return [...raw];
    final tags = [...widget.tags];
    final refused = <String>[];
    for (final text in raw) {
      final tag = text.trim();
      if (_accepts(tag, tags)) {
        tags.add(tag);
      } else if (tag.isNotEmpty) {
        refused.add(tag);
      }
    }
    if (tags.length > widget.tags.length) widget.onChanged!(tags);
    return refused;
  }

  /// Puts [text] in the field with the caret at its end.
  void _setText(String text) => _controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  /// Removes the tag at [index], then focuses the previous tag, or the
  /// input when it was the first one.
  void _remove(int index) {
    if (!_enabled) return;
    widget.onChanged!([...widget.tags]..removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (index > 0 && index - 1 < _tagNodes.length) {
        _tagNodes[index - 1].requestFocus();
      } else {
        _input.requestFocus();
      }
    });
  }

  /// Removes every tag and the typed text, and focuses the input.
  void _clear() {
    if (!_enabled) return;
    _controller.clear();
    widget.onChanged!(const []);
    _input.requestFocus();
  }

  /// Turns every delimited part of [text] into a tag, keeping the text
  /// after the last delimiter in the input.
  void _onTextChanged(String text) {
    final pattern = RegExp(widget.delimiters.map(RegExp.escape).join('|'));
    if (widget.delimiters.isEmpty || !text.contains(pattern)) return;
    final parts = text.split(pattern);
    final refused = _add(parts.take(parts.length - 1));
    // A single tag refused as its delimiter is typed at the end stays to
    // be fixed, as with Enter; the refused parts of pasted text are
    // dropped, leaving the text after the last delimiter.
    _setText(
      parts.length == 2 && refused.isNotEmpty && parts.last.isEmpty
          ? refused.single
          : parts.last,
    );
  }

  /// Adds the typed text as a tag, clearing the input when it is accepted.
  void _submit() {
    if (_add([_controller.text]).isEmpty) _controller.clear();
    _input.requestFocus();
  }

  /// Moves focus from the input to the last tag on Backspace in the empty
  /// input or on the start arrow at the start of the input.
  KeyEventResult _onInputKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final selection = _controller.selection;
    final atStart = selection.isCollapsed && selection.baseOffset == 0;
    final back = readingArrowsOf(context).back;
    final key = event.logicalKey;
    if (_tagNodes.isNotEmpty &&
        atStart &&
        (key == back ||
            (key == LogicalKeyboardKey.backspace &&
                _controller.text.isEmpty))) {
      _tagNodes.last.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Handles the keys of the tag at [index]: Backspace and Delete remove
  /// it, and the arrows move to the adjacent tag or to the input.
  KeyEventResult _onTagKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final (:back, :forward) = readingArrowsOf(context);
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      _remove(index);
      return KeyEventResult.handled;
    }
    if (key == back) {
      if (index > 0) _tagNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    if (key == forward) {
      index + 1 < _tagNodes.length
          ? _tagNodes[index + 1].requestFocus()
          : _input.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The suggestions matching [text] that are not tags yet.
  List<String> _options(String text) {
    final suggestions = widget.suggestions;
    if (suggestions == null || text.trim().isEmpty) return const [];
    return suggestions.suggestions(text.trim(), exclude: widget.tags.toSet());
  }

  /// Builds the focusable chip of the tag at [index], with its remove
  /// button when the field is editable.
  Widget _tag(int index) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tag = widget.tags[index];
    final strings = Oito2Localizations.of(context);
    final node = _tagNodes[index];
    final (fill, foreground, weight) = switch (widget.style) {
      Oito2TagsFieldStyle.filled => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        null,
      ),
      Oito2TagsFieldStyle.subtle when node.hasFocus => (
        semanticColorsOf(context).primaryText.withValues(alpha: 0.12),
        semanticColorsOf(context).primaryText,
        FontWeight.w500,
      ),
      Oito2TagsFieldStyle.subtle => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
        FontWeight.w500,
      ),
    };
    return Oito2FocusBorder(
      borderRadius: Oito2ShapeTheme.of(context).sAll,
      child: Focus(
        focusNode: node,
        onFocusChange: (_) => setState(() {}),
        onKeyEvent: (_, event) => _onTagKey(index, event),
        child: Semantics(
          label: tag,
          hint: _enabled ? strings.removeTagHint : null,
          child: Container(
            padding: EdgeInsetsDirectional.only(
              start: Oito2SpacingTheme.of(context).sm,
              end: _enabled
                  ? Oito2Spacing.xxs
                  : Oito2SpacingTheme.of(context).sm,
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: Oito2ShapeTheme.of(context).sAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(
                    tag,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: weight,
                    ),
                  ),
                ),
                if (_enabled)
                  Semantics(
                    button: true,
                    label: strings.removeItem(tag),
                    onTap: () => _remove(index),
                    excludeSemantics: true,
                    child: Tooltip(
                      message: strings.removeItem(tag),
                      excludeFromSemantics: true,
                      child: InkResponse(
                        mouseCursor: WidgetStateMouseCursor.clickable,
                        onTap: () => _remove(index),
                        canRequestFocus: false,
                        radius: 12,
                        child: Padding(
                          padding: EdgeInsets.all(
                            Oito2SpacingTheme.of(context).xs,
                          ),
                          child: Icon(
                            LucideIcons.x,
                            size: 14,
                            color: foreground,
                          ),
                        ),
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

  /// Builds the text input that follows the tags.
  Widget _buildInput(
    BuildContext context,
    TextEditingController controller,
    FocusNode focusNode,
    VoidCallback? onFieldSubmitted,
  ) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onInputKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 80),
        child: IntrinsicWidth(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            readOnly: !_enabled || _full,
            onChanged: _onTextChanged,
            onSubmitted: (_) {
              onFieldSubmitted?.call();
              if (_controller.text.isNotEmpty) _submit();
            },
            decoration: bareInputDecoration(
              hintText: widget.tags.isEmpty ? widget.hintText : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions;
    Widget input;
    if (suggestions == null) {
      input = _buildInput(context, _controller, _input, null);
    } else {
      input = RawAutocomplete<String>(
        textEditingController: _controller,
        focusNode: _input,
        displayStringForOption: suggestions.labelOf,
        optionsBuilder: (value) => _options(value.text),
        // A refused suggestion stays in the input, as a typed tag does.
        onSelected: (option) {
          final refused = _add([suggestions.labelOf(option)]);
          if (refused.isEmpty) _controller.clear();
        },
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
            _buildInput(context, controller, focusNode, onFieldSubmitted),
        optionsViewBuilder: (context, onSelected, options) =>
            AutocompleteOptionsView<String>(
              options: options.toList(),
              collection: suggestions,
              query: _controller.text,
              onSelected: onSelected,
              maxHeight: 240,
              width: 280,
            ),
      );
    }
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() {
        _hasFocus = focused;
        if (!focused) _showError = true;
      }),
      child: MouseRegion(
        cursor: _enabled ? SystemMouseCursors.text : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _input.requestFocus,
          // The text input joins the node of the whole field, which is the
          // touch target that focuses it.
          child: Oito2FieldLabel(
            label: widget.labelText,
            enabled: _enabled,
            child: Oito2TouchTarget(
              child: InputDecorator(
                isFocused: _hasFocus,
                isHovering: _hovered,
                isEmpty: widget.tags.isEmpty && _controller.text.isEmpty,
                decoration: InputDecoration(
                  enabled: _enabled,
                  errorText: _showError || formShowsErrors
                      ? formFieldError
                      : null,
                  suffixIcon:
                      widget.clearable && _enabled && widget.tags.isNotEmpty
                      ? IconButton(
                          onPressed: _clear,
                          tooltip: Oito2Localizations.of(context).clear,
                          icon: const Icon(LucideIcons.x),
                        )
                      : null,
                  // Centers one row in the control height, net of the visual
                  // density adjustment the decorator applies. Where tap
                  // targets are padded, the row is as tall as the 48-pixel
                  // targets of the tags, and the padding never goes below
                  // zero.
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Oito2SpacingTheme.of(context).sm,
                    vertical: math.max(
                      0,
                      (controlHeightOf(context) -
                              (padsTapTargets(context)
                                  ? Oito2Sizes.minTouchTarget
                                  : _rowHeight) -
                              Theme.of(context)
                                  .visualDensity
                                  .baseSizeAdjustment
                                  .dy) /
                          2,
                    ),
                  ),
                ),
                child: Wrap(
                  spacing: Oito2SpacingTheme.of(context).xs,
                  runSpacing: Oito2SpacingTheme.of(context).xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (var i = 0; i < widget.tags.length; i++)
                      Oito2TouchTarget(mergeSemantics: true, child: _tag(i)),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _rowHeight),
                      child: Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Oito2SpacingTheme.of(context).xs,
                          ),
                          child: input,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
