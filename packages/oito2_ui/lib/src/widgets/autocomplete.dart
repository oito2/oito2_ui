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

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../collections/list_collection.dart';
import '../l10n/oito2_localizations.dart';
import '../tokens/geometry.dart';
import 'form.dart';
import 'options_view.dart';
import 'touch_target.dart';
import 'widget_helpers.dart';

/// A text field that suggests items of a [collection] as the user types,
/// as a combobox.
///
/// Suggestions are the enabled items whose label contains the typed text,
/// ignoring case and accents, with the matches highlighted; with
/// [showAllWhenEmpty] every enabled item shows while the field is empty.
/// The Up and Down arrows move the highlight, Enter picks it, and Escape
/// closes the list. A live region announces the number of suggestions to
/// screen readers, or that none matched.
///
/// The error of [validator] or [required] shows under the field after it
/// loses focus, or at once after its [Oito2Form] found errors.
class Oito2Autocomplete<T extends Object> extends StatefulWidget {
  /// Creates an autocomplete field.
  ///
  /// Throws an [AssertionError] in debug builds when only one of
  /// [controller] and [focusNode] is given.
  const Oito2Autocomplete({
    super.key,
    this.participatesInForm = true,
    required this.collection,
    this.onSelected,
    this.initialValue,
    this.hintText,
    this.showAllWhenEmpty = false,
    this.optionsMaxHeight = 240,
    this.optionsWidth,
    this.controller,
    this.focusNode,
    this.labelText,
    this.validator,
    this.required = false,
  }) : assert((controller == null) == (focusNode == null));

  /// The items to suggest.
  final Oito2ListCollection<T> collection;

  /// Called with the picked item.
  final ValueChanged<T>? onSelected;

  /// The value of the item whose label fills the field initially; used
  /// only when no [controller] is given.
  final String? initialValue;

  /// The hint shown while the field is empty.
  final String? hintText;

  /// Whether every enabled item is suggested while the field is empty.
  final bool showAllWhenEmpty;

  /// The tallest the suggestion list grows before it scrolls.
  final double optionsMaxHeight;

  /// The width of the suggestion list; defaults to the field width.
  final double? optionsWidth;

  /// The field controller; give it together with [focusNode].
  final TextEditingController? controller;

  /// The field focus node; give it together with [controller].
  final FocusNode? focusNode;

  /// The field label, shown above the field by [Oito2FieldLabel].
  final String? labelText;

  /// Checks the text and returns an error message, or null to accept it.
  final String? Function(String text)? validator;

  /// Whether an empty field shows the localized "This field is required"
  /// error.
  final bool required;

  /// Whether the field registers with the closest [Oito2Form], taking
  /// part in its validation, error summary and dirty state; true by
  /// default. When false, the field shows its own errors as outside a
  /// form.
  final bool participatesInForm;

  @override
  State<Oito2Autocomplete<T>> createState() => _Oito2AutocompleteState<T>();
}

/// Owns the fallback controller and focus node of [Oito2Autocomplete],
/// caches the suggestions and builds the field with its live region.
class _Oito2AutocompleteState<T extends Object>
    extends State<Oito2Autocomplete<T>>
    with
        OwnedFocusNodeMixin,
        OwnedControllerMixin<Oito2Autocomplete<T>, TextEditingController>,
        Oito2FormFieldMixin {
  /// Whether the validation error shows, once the field lost focus.
  bool _showError = false;

  /// The text while the field has no unsaved changes.
  late String _cleanText;

  /// The text the form was last told about.
  late String _notifiedText;

  @override
  void initState() {
    super.initState();
    _cleanText = _notifiedText = _controller.text;
  }

  @override
  bool get participatesInForm => widget.participatesInForm;

  @override
  String? get formFieldLabel => widget.labelText ?? widget.hintText;

  @override
  FocusNode get formFieldFocusNode => _focusNode;

  @override
  String? get formFieldError {
    final text = _controller.text;
    if (widget.required && text.trim().isEmpty) {
      return Oito2Localizations.of(context).fieldRequired;
    }
    return widget.validator?.call(text);
  }

  @override
  bool get isFormFieldDirty => _controller.text != _cleanText;

  @override
  void showFormFieldError() {
    if (mounted) setState(() => _showError = true);
  }

  @override
  void markFormFieldClean() => _cleanText = _controller.text;

  @override
  void resetFormField() {
    setState(() => _showError = false);
    if (_controller.text != _cleanText) _controller.text = _cleanText;
  }

  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  TextEditingController createOwnedController() => TextEditingController(
    text: switch (widget.collection.find(widget.initialValue)) {
      final item? => widget.collection.labelOf(item),
      null => '',
    },
  );

  @override
  void onControllerChange() => _onText();

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  @override
  void onEffectiveFocusChange() {
    if (!_focusNode.hasFocus) _showError = true;
    _onText();
  }

  TextEditingController get _controller => effectiveController;

  FocusNode get _focusNode => effectiveFocusNode;

  @override
  void didUpdateWidget(Oito2Autocomplete<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showAllWhenEmpty != widget.showAllWhenEmpty) {
      _lastQuery = null;
    }
  }

  /// Rebuilds to refresh the suggestions and the announcement, and tells
  /// the form when the text changed.
  void _onText() {
    setState(() {});
    final text = _controller.text;
    if (text != _notifiedText) {
      _notifiedText = text;
      notifyFormFieldChanged();
    }
  }

  Oito2ListCollection<T>? _optionsSource;
  String? _lastQuery;
  List<T> _lastOptions = const [];

  /// Returns the items matching [text], reusing the last result while
  /// the text and the collection stay the same.
  List<T> _options(String text) {
    final collection = widget.collection;
    if (identical(_optionsSource, collection) && text == _lastQuery) {
      return _lastOptions;
    }
    _optionsSource = collection;
    _lastQuery = text;
    if (text.isEmpty && !widget.showAllWhenEmpty) {
      return _lastOptions = const [];
    }
    return _lastOptions = collection.suggestions(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Oito2Localizations.of(context);
    final text = _controller.text;
    final count = _options(text).length;
    final announcement =
        !_focusNode.hasFocus || (text.isEmpty && !widget.showAllWhenEmpty)
        ? ''
        : count == 0
        ? l10n.noResults
        : l10n.resultCount(count);

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        clipBehavior: Clip.none,
        children: [
          RawAutocomplete<T>(
            textEditingController: _controller,
            focusNode: _focusNode,
            displayStringForOption: widget.collection.labelOf,
            optionsBuilder: (value) => _options(value.text),
            onSelected: widget.onSelected,
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
                Oito2FieldLabel(
                  label: widget.labelText,
                  child: Oito2TouchTarget(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      onSubmitted: (_) => onSubmitted(),
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        errorText: _showError || formShowsErrors
                            ? formFieldError
                            : null,
                        suffixIcon: const Icon(
                          LucideIcons.chevrons_up_down,
                          size: Oito2Sizes.iconSize,
                        ),
                      ),
                    ),
                  ),
                ),
            optionsViewBuilder: (context, onSelected, options) =>
                AutocompleteOptionsView<T>(
                  options: options.toList(),
                  collection: widget.collection,
                  query: text,
                  onSelected: onSelected,
                  maxHeight: widget.optionsMaxHeight,
                  width:
                      widget.optionsWidth ??
                      (constraints.hasBoundedWidth
                          ? constraints.maxWidth
                          : 280),
                ),
          ),
          Semantics(
            liveRegion: true,
            label: announcement,
            child: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
