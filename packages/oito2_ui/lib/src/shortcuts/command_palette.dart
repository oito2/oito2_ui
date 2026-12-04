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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../collections/text_folding.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/extensions/spacing_theme.dart';
import '../widgets/highlighted_text.dart';
import '../widgets/search.dart';
import 'commands.dart';
import 'shortcut_widgets.dart';

/// Opens the command palette over [context]: a search field above the
/// commands available at [context] (or [commands] when given), each with
/// its shortcut. Disabled commands are left out, [commands] included.
///
/// Typing filters the commands to those whose label, description, group
/// and keywords contain every typed word, ignoring case and accents.
/// Commands whose label starts with the first word come first, then those
/// whose label contains every word. The arrow keys move the highlight,
/// Enter or a click closes the palette and runs a command, and Escape
/// closes it.
Future<void> showOito2CommandPalette(
  BuildContext context, {
  List<Oito2Command>? commands,
}) {
  final available = [
    for (final command in commands ?? Oito2Commands.availableAt(context))
      if (command.enabled) command,
  ];
  return showDialog<void>(
    context: context,
    builder: (context) => _CommandPalette(commands: available),
  );
}

/// The command palette dialog over [commands].
class _CommandPalette extends StatefulWidget {
  const _CommandPalette({required this.commands});

  final List<Oito2Command> commands;

  @override
  State<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<_CommandPalette> {
  String _query = '';
  int _highlight = 0;
  final _scroll = ScrollController();
  final _highlightKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Each command with its folded label and its folded searchable text,
  /// computed once.
  late final List<(Oito2Command, String, String)> _folded = [
    for (final command in widget.commands)
      (
        command,
        foldText(command.label),
        foldText(
          [
            command.label,
            command.description ?? '',
            command.group ?? '',
            ...command.keywords,
          ].join(' '),
        ),
      ),
  ];

  /// The commands that contain every word of the query, best match first.
  List<Oito2Command> get _matches {
    final words = foldWords(_query);
    final scored = <(int, Oito2Command)>[];
    for (final (command, label, text) in _folded) {
      if (!words.every(text.contains)) continue;
      final score = words.isEmpty
          ? 1
          : label.startsWith(words.first)
          ? 0
          : words.every(label.contains)
          ? 1
          : 2;
      scored.add((score, command));
    }
    // A stable sort keeps the scope and declaration order within a score.
    mergeSort(scored, compare: (a, b) => a.$1 - b.$1);
    return [for (final (_, command) in scored) command];
  }

  /// Closes the palette and runs [command].
  void _run(Oito2Command command) {
    Navigator.of(context).pop();
    command.onInvoke();
  }

  /// Moves the highlight by [step] among [count] matches, wrapping around,
  /// and scrolls it into view after the frame.
  void _move(int step, int count) {
    if (count == 0) return;
    setState(() => _highlight = (_highlight + step) % count);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(step, count));
  }

  /// Scrolls the list so the highlighted command is visible; the first and
  /// last commands scroll to the ends, since they may not be built yet.
  void _reveal(int step, int count) {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (_highlight == 0) {
      position.jumpTo(position.minScrollExtent);
    } else if (_highlight == count - 1) {
      position.jumpTo(position.maxScrollExtent);
    } else if (_highlightKey.currentContext case final item?) {
      Scrollable.ensureVisible(
        item,
        alignmentPolicy: step < 0
            ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Oito2Localizations.of(context);
    final matches = _matches;
    if (_highlight >= matches.length) _highlight = 0;
    return Align(
      alignment: const Alignment(0, -0.6),
      child: Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 440),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _move(1, matches.length),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _move(-1, matches.length),
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(Oito2SpacingTheme.of(context).md),
                  child: Oito2SearchField(
                    autofocus: true,
                    hintText: l10n.commandPaletteHint,
                    onChanged: (query) => setState(() {
                      _query = query;
                      _highlight = 0;
                    }),
                    onSubmitted: (_) {
                      if (matches.isNotEmpty) _run(matches[_highlight]);
                    },
                    onEscape: () => Navigator.of(context).pop(),
                  ),
                ),
                if (matches.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(Oito2SpacingTheme.of(context).xl),
                    child: Text(
                      l10n.noCommandsFound,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      controller: _scroll,
                      shrinkWrap: true,
                      padding: EdgeInsets.only(
                        bottom: Oito2SpacingTheme.of(context).sm,
                      ),
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final command = matches[index];
                        final shortcut = command.shortcut;
                        final description = command.description;
                        final group = command.group;
                        final subtitle = [?group, ?description].join(' · ');
                        return ListTile(
                          key: index == _highlight ? _highlightKey : null,
                          selected: index == _highlight,
                          leading: command.icon == null
                              ? null
                              : Icon(command.icon),
                          title: Oito2HighlightedText(
                            command.label,
                            query: _query,
                          ),
                          subtitle: subtitle.isEmpty ? null : Text(subtitle),
                          trailing: shortcut == null
                              ? null
                              : Oito2ShortcutLabel(shortcut),
                          onTap: () => _run(command),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
