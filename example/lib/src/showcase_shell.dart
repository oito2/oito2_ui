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

import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_syntax/oito2_ui_syntax.dart';
import 'package:oito2_ui_themes/oito2_ui_themes.dart';
import 'package:url_launcher/url_launcher.dart';

import 'showcase_catalog.dart';
import 'showcase_options.dart';
import 'showcase_router.dart';

/// The width from which the sidebar sits beside the page; narrower
/// windows open it as a drawer.
const _breakpoint = 620.0;

/// The width of the sidebar in the drawer.
const _drawerWidth = 280.0;

/// The id of the Settings entry at the foot of the sidebar.
const _settingsId = '#settings';

/// The GitHub URL of the repository folder that holds the page sources.
const _sourceUrl =
    'https://github.com/oito2/oito2_ui/blob/main/example/lib/src/pages/';

/// The showcase shell, in the oito2 frame and islands layout: a bar with
/// the sidebar toggle, the Pages, View and Help menus, the command search
/// and the appearance actions; the sidebar with the pages by group; and
/// the selected page on an island, under a header with its name and
/// group.
///
/// Compact mode collapses the sidebar to its icons. On narrow windows and
/// touch platforms the sidebar opens as a drawer from the toggle.
///
/// The selected page is kept in [location], which the app's router mirrors
/// in the web address as `#/<slug>`, so a page can be linked to and the
/// browser's back and forward buttons move between pages. An empty
/// address shows the first page, Getting Started.
class ShowcaseShell extends StatefulWidget {
  /// Creates the shell.
  const ShowcaseShell({
    super.key,
    required this.controller,
    required this.colors,
    required this.location,
  });

  /// The showcase options.
  final ShowcaseController controller;

  /// The active scheme colors.
  final Oito2ColorTheme colors;

  /// The slug of the page shown, shared with the router.
  final ShowcaseLocation location;

  @override
  State<ShowcaseShell> createState() => _ShowcaseShellState();
}

class _ShowcaseShellState extends State<ShowcaseShell> {
  late ShowcasePage _selected = _pageAt(widget.location.value);
  String _query = '';
  final _searchFocus = FocusNode(debugLabel: 'Page search');
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// The guards of the shown page with unsaved changes, asked before the
  /// shell switches pages.
  final _leave = Oito2UnsavedChangesController();
  final _searchController = TextEditingController();

  /// Whether the last build put the sidebar in a drawer.
  bool _drawer = false;

  /// Returns the page of [slug], or the first page when no page has it.
  static ShowcasePage _pageAt(String slug) =>
      showcasePages.where((p) => p.slug == slug).firstOrNull ??
      showcasePages.first;

  List<ShowcasePage> get _filtered => _query.isEmpty
      ? showcasePages
      : [
          for (final page in showcasePages)
            if (page.title.toLowerCase().contains(_query.toLowerCase()) ||
                page.slug.contains(_query.toLowerCase()))
              page,
        ];

  @override
  void initState() {
    super.initState();
    widget.location.addListener(_onLocation);
    widget.controller.addListener(_onOptionsChanged);
  }

  @override
  void didUpdateWidget(ShowcaseShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      oldWidget.location.removeListener(_onLocation);
      widget.location.addListener(_onLocation);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onOptionsChanged);
      widget.controller.addListener(_onOptionsChanged);
    }
  }

  @override
  void dispose() {
    widget.location.removeListener(_onLocation);
    widget.controller.removeListener(_onOptionsChanged);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Rebuilds the shell whenever the options change, so the options it
  /// reads, such as the compact mode, take effect.
  void _onOptionsChanged() => setState(() {});

  /// Follows an address change: shows the page it names, or the first
  /// page when it names none.
  void _onLocation() {
    final page = _pageAt(widget.location.value);
    if (page != _selected) _goTo(page, publish: false);
  }

  /// Filters the sidebar pages by [query].
  void _search(String query) => setState(() => _query = query);

  /// Moves the keyboard focus to the page search, opening the drawer or
  /// expanding the collapsed sidebar first.
  void _focusSearch() {
    if (_drawer) {
      _scaffoldKey.currentState?.openDrawer();
    } else if (widget.controller.value.compactMode) {
      widget.controller.update((o) => o.copyWith(compactMode: false));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  /// Opens the drawer on narrow windows and touch platforms; collapses or
  /// expands the sidebar otherwise.
  void _toggleSidebar() {
    if (_drawer) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      widget.controller.update((o) => o.copyWith(compactMode: !o.compactMode));
    }
  }

  /// Opens the command palette with the commands available where the
  /// keyboard focus is, so page-level commands are listed too.
  void _openPalette() => showOito2CommandPalette(
    FocusManager.instance.primaryFocus?.context ?? context,
  );

  /// Opens the keyboard shortcuts help with the commands available where
  /// the keyboard focus is, so page-level shortcuts are listed too.
  void _openShortcutsHelp() => showOito2ShortcutsHelp(
    FocusManager.instance.primaryFocus?.context ?? context,
  );

  /// Cycles the theme mode: system, light, dark.
  void _cycleThemeMode() => widget.controller.update(
    (o) => o.copyWith(
      themeMode: switch (o.themeMode) {
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      },
    ),
  );

  /// The app-wide commands: palette, shortcuts help, search, settings,
  /// appearance and one "Go to" command per page.
  List<Oito2Command> _commands() {
    final options = widget.controller.value;
    return [
      Oito2Command(
        id: 'app.palette',
        label: 'Show all commands',
        icon: LucideIcons.command,
        shortcut: Oito2Shortcut.parse('Mod+K'),
        onInvoke: _openPalette,
      ),
      Oito2Command.shortcutsHelp(
        label: 'Keyboard shortcuts',
        keywords: const ['help', 'keys'],
        onInvoke: _openShortcutsHelp,
      ),
      Oito2Command(
        id: 'app.search',
        label: 'Search pages',
        icon: LucideIcons.search,
        shortcut: Oito2Shortcut.parse('Mod+F'),
        onInvoke: _focusSearch,
      ),
      Oito2Command(
        id: 'app.settings',
        label: 'Open settings',
        icon: LucideIcons.settings,
        keywords: const ['preferences'],
        shortcut: Oito2Shortcut.parse('Mod+,'),
        onInvoke: _openSettings,
      ),
      Oito2Command(
        id: 'app.theme',
        label: 'Switch light, dark or system style',
        group: 'Appearance',
        icon: LucideIcons.sun_moon,
        shortcut: Oito2Shortcut.parse('Mod+Shift+L'),
        enabled: options.preset == null,
        onInvoke: _cycleThemeMode,
      ),
      Oito2Command(
        id: 'app.contrast',
        label: 'Toggle high contrast',
        group: 'Appearance',
        icon: LucideIcons.contrast,
        onInvoke: () => widget.controller.update(
          (o) => o.copyWith(highContrast: !o.highContrast),
        ),
      ),
      Oito2Command(
        id: 'app.compact',
        label: 'Toggle compact mode',
        group: 'Appearance',
        icon: LucideIcons.panel_left,
        keywords: const ['sidebar', 'collapse'],
        onInvoke: () => widget.controller.update(
          (o) => o.copyWith(compactMode: !o.compactMode),
        ),
      ),
      Oito2Command(
        id: 'app.source',
        label: 'View the source of this page',
        icon: LucideIcons.file_code,
        onInvoke: () => _showSource(_selected),
      ),
      Oito2Command(
        id: 'app.home',
        label: 'Go to the first page',
        group: 'Pages',
        icon: LucideIcons.house,
        shortcut: Oito2Shortcut.parse('G H'),
        onInvoke: () => _goTo(showcasePages.first),
      ),
      ..._pageCommands,
    ];
  }

  /// One "Go to" command per page, built once: they don't depend on the
  /// options or the search.
  late final List<Oito2Command> _pageCommands = [
    for (final page in showcasePages)
      Oito2Command(
        id: 'page.${page.slug}',
        label: 'Go to ${page.title}',
        group: 'Pages',
        icon: page.icon,
        keywords: [page.slug],
        onInvoke: () => _goTo(page),
      ),
  ];

  /// Shows [page] once the guards of the shown page allow leaving it, and
  /// writes its slug to the address when [publish]. When the guards
  /// refuse, the address goes back to the shown page.
  void _goTo(ShowcasePage page, {bool publish = true}) {
    if (page == _selected || !_leave.hasUnsavedChanges) {
      _show(page, publish: publish);
      return;
    }
    _leave.confirmLeave().then((confirmed) {
      if (!mounted) return;
      if (confirmed) {
        _show(page, publish: publish);
      } else if (widget.location.value != _selected.slug) {
        widget.location.value = _selected.slug;
      }
    });
  }

  /// Shows [page] and, when [publish], writes its slug to the location,
  /// which the router turns into a new history entry.
  void _show(ShowcasePage page, {bool publish = true}) {
    setState(() => _selected = page);
    if (publish) widget.location.value = page.slug;
  }

  /// Shows the source of [page] in a dialog.
  void _showSource(ShowcasePage page) => showDialog<void>(
    context: context,
    builder: (context) => _SourceDialog(page: page),
  );

  void _openSettings() => showDialog<void>(
    context: context,
    builder: (context) => _SettingsDialog(controller: widget.controller),
  );

  /// Shows the page or opens the settings for the sidebar entry [id], and
  /// closes the drawer.
  void _onSidebarSelected(Object id) {
    if (_drawer) _scaffoldKey.currentState?.closeDrawer();
    if (id == _settingsId) {
      _openSettings();
      return;
    }
    _goTo(showcasePages.firstWhere((page) => page.slug == id));
  }

  @override
  Widget build(BuildContext context) {
    final platform = Oito2SystemScope.of(context).platform;
    final commands = _commands();
    // The sidebar and the commands ask the guards of the shown page
    // before they switch pages.
    return Oito2UnsavedChangesScope(
      controller: _leave,
      child: Oito2Commands(
        commands: commands,
        // Gives the shell the initial focus, so the shortcuts work before
        // the user clicks anything.
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              _drawer =
                  platform.usesTouchInput || constraints.maxWidth < _breakpoint;
              return _frame(context, platform, commands);
            },
          ),
        ),
      ),
    );
  }

  /// The frame: the bar, the sidebar beside the page island or in a
  /// drawer, and the page island.
  Widget _frame(
    BuildContext context,
    Oito2Platform platform,
    List<Oito2Command> commands,
  ) {
    final frame = Oito2ChromeColors.maybeOf(context)?.frame;
    final collapsed = widget.controller.value.compactMode;
    const gap = Oito2Spacing.sm;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: frame,
      appBar: Oito2WindowTitleBar(
        platform: platform,
        backgroundColor: frame,
        border: BorderSide.none,
        interactiveTitle: true,
        leadingWidth: 96,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Oito2SidebarToggleButton(
              collapsed: _drawer || collapsed,
              onPressed: _toggleSidebar,
            ),
            Oito2MenuBar(children: _menus(commands)),
          ],
        ),
        title: Oito2CommandSearchButton(onPressed: _openPalette),
        actions: [
          _ThemeModeButton(controller: widget.controller),
          _SchemeMenu(controller: widget.controller),
          _HighContrastButton(controller: widget.controller),
        ],
      ),
      drawer: _drawer
          ? Drawer(
              width: _drawerWidth,
              backgroundColor: frame,
              child: SafeArea(child: _sidebar(width: _drawerWidth)),
            )
          : null,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_drawer) _sidebar(collapsed: collapsed),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: _drawer ? gap : 0,
                end: gap,
                bottom: gap,
              ),
              child: Oito2Island(child: _page(_selected)),
            ),
          ),
        ],
      ),
    );
  }

  /// The menus of the bar, built from [commands]: Pages, View and Help.
  List<Widget> _menus(List<Oito2Command> commands) {
    Widget item(String id) {
      final command = commands.firstWhere((c) => c.id == id);
      return _CommandMenuItem(command: command);
    }

    return [
      SubmenuButton(
        menuChildren: [
          item('app.search'),
          item('app.home'),
          const Divider(height: 1),
          item('app.settings'),
        ],
        child: const Text('Pages'),
      ),
      SubmenuButton(
        menuChildren: [
          item('app.theme'),
          item('app.contrast'),
          item('app.compact'),
          const Divider(height: 1),
          item('app.source'),
        ],
        child: const Text('View'),
      ),
      SubmenuButton(
        menuChildren: [item('app.palette'), item(Oito2Command.shortcutsHelpId)],
        child: const Text('Help'),
      ),
    ];
  }

  /// The sidebar: the page search, the pages by group and Settings at the
  /// foot; [collapsed] shows only the icons.
  Widget _sidebar({bool collapsed = false, double width = 220}) {
    final filtered = _filtered;
    return Oito2Sidebar(
      collapsed: collapsed,
      width: width,
      selected: _selected.slug,
      onSelected: _onSidebarSelected,
      header: Oito2SearchField(
        focusNode: _searchFocus,
        controller: _searchController,
        onChanged: _search,
      ),
      collapsedHeader: IconButton(
        tooltip: 'Search pages',
        icon: const Icon(LucideIcons.search),
        onPressed: _focusSearch,
      ),
      sections: [
        for (final group in ShowcaseGroup.values)
          if (filtered.any((page) => page.group == group))
            Oito2SidebarSection(
              title: group.label,
              items: [
                for (final page in filtered)
                  if (page.group == group)
                    Oito2SidebarItem(
                      id: page.slug,
                      icon: Icon(page.icon),
                      label: page.title,
                    ),
              ],
            ),
      ],
      footer: const Oito2SidebarSection(
        items: [
          Oito2SidebarItem(
            id: _settingsId,
            icon: Icon(LucideIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  /// The content of the page island: the header with the name and group
  /// of [page] and its source button, and the page below.
  Widget _page(ShowcasePage page) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The header lines up with the page content, which keeps the lg
      // spacing from the island edges.
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Oito2Spacing.lg,
          Oito2Spacing.md,
          Oito2Spacing.md,
          0,
        ),
        child: Oito2PageHeader(
          title: Text(page.title),
          subtitle: Text(page.group.label),
          actions: [
            IconButton(
              tooltip: 'View source',
              icon: const Icon(LucideIcons.file_code),
              onPressed: () => _showSource(page),
            ),
          ],
        ),
      ),
      Expanded(
        child: KeyedSubtree(
          key: ValueKey(page.slug),
          child: Builder(
            builder: (context) => page.builder(context, widget.colors),
          ),
        ),
      ),
    ],
  );
}

/// A menu entry that runs [command], with its icon and its shortcut.
class _CommandMenuItem extends StatelessWidget {
  const _CommandMenuItem({required this.command});

  final Oito2Command command;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortcut = command.shortcut;
    final icon = command.icon;
    return MenuItemButton(
      leadingIcon: icon == null ? null : Icon(icon),
      trailingIcon: shortcut == null
          ? null
          : Text(
              shortcut.label(theme.platform),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      onPressed: command.enabled ? command.onInvoke : null,
      child: Text(command.label),
    );
  }
}

/// Cycles the theme mode: system, light, dark. Hidden while a preset is
/// selected, since presets have a fixed brightness.
class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton({required this.controller});

  final ShowcaseController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ShowcaseOptions>(
    valueListenable: controller,
    builder: (context, options, _) => _build(context, options),
  );

  Widget _build(BuildContext context, ShowcaseOptions options) {
    if (options.preset != null) return const SizedBox.shrink();
    final (icon, label, next) = switch (options.themeMode) {
      ThemeMode.system => (
        LucideIcons.sun_moon,
        'System style',
        ThemeMode.light,
      ),
      ThemeMode.light => (LucideIcons.sun, 'Light style', ThemeMode.dark),
      ThemeMode.dark => (LucideIcons.moon, 'Dark style', ThemeMode.system),
    };
    return IconButton(
      tooltip: label,
      icon: Icon(icon),
      onPressed: () => controller.update((o) => o.copyWith(themeMode: next)),
    );
  }
}

/// Toggles high contrast on the scheme in use, the base one or a preset.
class _HighContrastButton extends StatelessWidget {
  const _HighContrastButton({required this.controller});

  final ShowcaseController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ShowcaseOptions>(
    valueListenable: controller,
    builder: (context, options, _) => _build(context, options),
  );

  Widget _build(BuildContext context, ShowcaseOptions options) {
    return Oito2IconButton(
      tooltip: 'High contrast',
      isSelected: options.highContrast,
      icon: const Icon(LucideIcons.contrast),
      onPressed: () =>
          controller.update((o) => o.copyWith(highContrast: !o.highContrast)),
    );
  }
}

/// Selects the base scheme with an accent color, or a preset.
class _SchemeMenu extends StatelessWidget {
  const _SchemeMenu({required this.controller});

  final ShowcaseController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ShowcaseOptions>(
    valueListenable: controller,
    builder: (context, options, _) => _build(context, options),
  );

  Widget _build(BuildContext context, ShowcaseOptions options) {
    final system = Oito2SystemScope.of(context).accentColor;
    Widget check(bool selected) => selected
        ? const Icon(LucideIcons.check)
        : const SizedBox.square(dimension: Oito2Sizes.iconSize);
    return MenuAnchor(
      menuChildren: [
        SubmenuButton(
          leadingIcon: Icon(
            LucideIcons.circle,
            color: options.accentFor(Oito2SystemScope.of(context)),
          ),
          menuChildren: [
            for (final accent in Oito2AccentColor.values)
              MenuItemButton(
                leadingIcon: check(
                  options.preset == null && options.accent == accent,
                ),
                trailingIcon: Icon(LucideIcons.circle, color: accent.color),
                onPressed: () => controller.update(
                  (o) => o.copyWith(clearPreset: true, accent: accent),
                ),
                child: Text(accent.name),
              ),
            const Divider(height: 1),
            MenuItemButton(
              closeOnActivate: false,
              leadingIcon: check(options.followSystemAccent),
              trailingIcon: Icon(
                LucideIcons.circle,
                color: system ?? options.accent.color,
              ),
              onPressed: () => controller.update(
                (o) => o.copyWith(
                  clearPreset: true,
                  followSystemAccent: !o.followSystemAccent,
                ),
              ),
              child: Text(
                system == null
                    ? 'Follow the system accent (unavailable)'
                    : 'Follow the system accent',
              ),
            ),
          ],
          child: const Text('oito2'),
        ),
        const Divider(height: 1),
        for (final preset in Oito2ThemePreset.values)
          MenuItemButton(
            leadingIcon: check(options.preset == preset),
            onPressed: () =>
                controller.update((o) => o.copyWith(preset: preset)),
            child: Text(preset.label),
          ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: 'Color scheme',
        icon: const Icon(LucideIcons.palette),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}

/// Shows the source of a page, with a link to it on GitHub.
class _SourceDialog extends StatefulWidget {
  const _SourceDialog({required this.page});

  final ShowcasePage page;

  @override
  State<_SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<_SourceDialog> {
  late final Future<String> _source = DefaultAssetBundle.of(context)
      .loadString(widget.page.sourceAsset)
      .then(_withoutLicenseHeader);

  /// Drops the license comment at the top of a source file, which every
  /// page repeats.
  static String _withoutLicenseHeader(String source) {
    final lines = source.split('\n');
    final start = lines.indexWhere((line) => !line.startsWith('//'));
    return lines.skip(start < 0 ? 0 : start).join('\n').trimLeft();
  }

  /// A generic message for a source that didn't load; the details go to
  /// the debug log.
  Widget _sourceError(Object error) {
    debugPrint('Could not load ${widget.page.source}: $error');
    return const Center(child: Text('Could not load the source.'));
  }

  /// Opens the source on GitHub, telling the user when no browser opens.
  Future<void> _openOnGitHub() async {
    final opened = await launchUrl(
      Uri.parse('$_sourceUrl${widget.page.source}'),
    ).catchError((Object _) => false);
    if (!opened && mounted) {
      Oito2Toaster.maybeOf(context)?.show(
        const Oito2Toast(
          title: 'Could not open the browser',
          type: Oito2InfoType.warning,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: size.width.clamp(0, 860),
        height: size.height * 0.8,
        child: Column(
          children: [
            Oito2DialogTitleBar(title: Text(widget.page.source)),
            Expanded(
              child: FutureBuilder<String>(
                future: _source,
                builder: (context, snapshot) => switch (snapshot) {
                  AsyncSnapshot(:final data?) => SingleChildScrollView(
                    padding: const EdgeInsets.all(Oito2Spacing.lg),
                    child: SizedBox(
                      width: double.infinity,
                      child: Oito2CodeBlock(
                        code: data.trimRight(),
                        language: 'dart',
                        showLineNumbers: true,
                      ),
                    ),
                  ),
                  AsyncSnapshot(:final error?) => _sourceError(error),
                  _ => const Center(
                    child: Oito2CircularProgressIndicator(
                      semanticsLabel: 'Loading the source',
                    ),
                  ),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Oito2Spacing.md),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  icon: const Icon(LucideIcons.external_link),
                  label: const Text('Open on GitHub'),
                  onPressed: _openOnGitHub,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The showcase settings: layout, direction, language, control size,
/// corner roundness, spacing and, for a native window that can switch
/// them, the window decorations.
class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog({required this.controller});

  final ShowcaseController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 460,
        child: ValueListenableBuilder<ShowcaseOptions>(
          valueListenable: controller,
          builder: (context, options, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Oito2DialogTitleBar(title: Text('Settings')),
              // Scrolls when the window is too short for every setting.
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Oito2Spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Oito2Spacing.sm,
                    children: [
                      Oito2SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Compact mode'),
                        subtitle: const Text('Icons-only sidebar'),
                        value: options.compactMode,
                        onChanged: (v) => controller.update(
                          (o) => o.copyWith(compactMode: v),
                        ),
                      ),
                      Oito2SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Right to left'),
                        value: options.rtl,
                        onChanged: (v) =>
                            controller.update((o) => o.copyWith(rtl: v)),
                      ),
                      Text('Language', style: textTheme.titleSmall),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: '', label: Text('System')),
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'pt', label: Text('Português')),
                        ],
                        selected: {options.locale?.languageCode ?? ''},
                        onSelectionChanged: (values) => controller.update(
                          (o) => switch (values.single) {
                            'en' => o.copyWith(locale: const Locale('en')),
                            'pt' => o.copyWith(
                              locale: const Locale('pt', 'BR'),
                            ),
                            _ => o.copyWith(clearLocale: true),
                          },
                        ),
                      ),
                      const SizedBox(height: Oito2Spacing.sm),
                      Text('Control size', style: textTheme.titleSmall),
                      SegmentedButton<ShowcaseDensity>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ShowcaseDensity.auto,
                            label: Text('Automatic'),
                          ),
                          ButtonSegment(
                            value: ShowcaseDensity.desktop,
                            label: Text('Desktop'),
                          ),
                          ButtonSegment(
                            value: ShowcaseDensity.touch,
                            label: Text('Touch'),
                          ),
                        ],
                        selected: {options.density},
                        onSelectionChanged: (values) => controller.update(
                          (o) => o.copyWith(density: values.single),
                        ),
                      ),
                      const SizedBox(height: Oito2Spacing.sm),
                      Text('Roundness', style: textTheme.titleSmall),
                      SegmentedButton<Oito2Roundness?>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: null, label: Text('System')),
                          ButtonSegment(
                            value: Oito2Roundness.round,
                            label: Text('Round'),
                          ),
                          ButtonSegment(
                            value: Oito2Roundness.slightlyRound,
                            label: Text('Slightly round'),
                          ),
                          ButtonSegment(
                            value: Oito2Roundness.square,
                            label: Text('Square'),
                          ),
                        ],
                        selected: {options.roundness},
                        onSelectionChanged: (values) => controller.update(
                          (o) => switch (values.single) {
                            null => o.copyWith(clearRoundness: true),
                            final roundness => o.copyWith(roundness: roundness),
                          },
                        ),
                      ),
                      const SizedBox(height: Oito2Spacing.sm),
                      Text('Spacing', style: textTheme.titleSmall),
                      SegmentedButton<Oito2Density?>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: null, label: Text('System')),
                          ButtonSegment(
                            value: Oito2Density.compact,
                            label: Text('Compact'),
                          ),
                          ButtonSegment(
                            value: Oito2Density.standard,
                            label: Text('Standard'),
                          ),
                          ButtonSegment(
                            value: Oito2Density.spacious,
                            label: Text('Spacious'),
                          ),
                        ],
                        selected: {options.spacing},
                        onSelectionChanged: (values) => controller.update(
                          (o) => switch (values.single) {
                            null => o.copyWith(clearSpacing: true),
                            final spacing => o.copyWith(spacing: spacing),
                          },
                        ),
                      ),
                      const SizedBox(height: Oito2Spacing.sm),
                      Text('Font', style: textTheme.titleSmall),
                      SegmentedButton<ShowcaseFont>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ShowcaseFont.inter,
                            label: Text('Inter'),
                          ),
                          ButtonSegment(
                            value: ShowcaseFont.notoSans,
                            label: Text('Noto Sans'),
                          ),
                          ButtonSegment(
                            value: ShowcaseFont.system,
                            label: Text('System'),
                          ),
                        ],
                        selected: {options.font},
                        onSelectionChanged: (values) async {
                          final font = values.single;
                          await font.load();
                          controller.update((o) => o.copyWith(font: font));
                        },
                      ),
                      if (Oito2WindowScope.maybeOf(context)
                          is Oito2WindowDecorator) ...[
                        const SizedBox(height: Oito2Spacing.sm),
                        Text('Window decoration', style: textTheme.titleSmall),
                        SegmentedButton<Oito2DecorationMode>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: Oito2DecorationMode.auto,
                              label: Text('Automatic'),
                            ),
                            ButtonSegment(
                              value: Oito2DecorationMode.clientSide,
                              label: Text('App'),
                            ),
                            ButtonSegment(
                              value: Oito2DecorationMode.serverSide,
                              label: Text('System'),
                            ),
                          ],
                          selected: {options.decoration},
                          onSelectionChanged: (values) => controller.update(
                            (o) => o.copyWith(decoration: values.single),
                          ),
                        ),
                      ],
                    ],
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
