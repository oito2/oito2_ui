# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- **Themes and tokens:** `Oito2Theme` (`light`, `dark`, `fromColors`, `fromSystem` and `fromPreferences`), Material 3 themes built on WCAG-checked oito2 color schemes (`Oito2ColorTheme`, `Oito2ColorRoles`), with high-contrast variants, the system or brand accent color, three corner roundness levels (`Oito2Roundness`), three densities (`Oito2Density`, `Oito2SpacingTheme`), control sizes and tap targets per platform and the bundled Inter font. The design tokens (`Oito2Radius`, `Oito2Spacing`, `Oito2Sizes`, `Oito2Typography` and the palettes), the semantic, chrome and syntax color extensions and the `Oito2Contrast` WCAG helpers.
- **Platform and system settings:** `Oito2Platform`, `Oito2DesktopEnvironment`, window button layouts with the GNOME, KDE and Xfce parsers, and `Oito2SystemSettings` with `Oito2SystemScope` (color scheme, high contrast, accent, reduced motion, text scale, cursor size, roundness and density).
- **Appearance:** `Oito2AppearancePreferences` and `Oito2AppearancePanel`, a settings panel for the style, high contrast, accent color, corners, spacing and window decorations.
- **Window chrome:** `Oito2TitleBar`, `Oito2WindowTitleBar`, `Oito2HeaderBar` and `Oito2DialogTitleBar`, with window buttons drawn in the style of GNOME, KDE, Xfce, COSMIC, Windows and macOS; the `Oito2WindowController` contract, with optional window menu, resizing, close guard and decoration switching; `Oito2DecorationMode`, client-side or server-side decorations by desktop; and `Oito2StatusBar`.
- **Layout and navigation:** the frame and islands layout (`Oito2Sidebar`, `Oito2MenuBar`, `Oito2Island` and `Oito2PageHeader`), `Oito2NavigationPage` with `Oito2NavigationRail`, `Oito2MasterDetailPage`, `Oito2PanedView` with a collapsible pane, `Oito2Splitter`, `Oito2FloatingPanel`, tabs (`Oito2TabBar`, `Oito2VerticalTabs`), `Oito2Breadcrumb`, `Oito2Steps`, `Oito2Pagination`, `Oito2TableOfContents`, `Oito2Carousel`, and containers such as `Oito2Section`, `Oito2Tile`, `Oito2Banner` and `Oito2ExpansionPanel`.
- **Controls:** painted check boxes, radio buttons, switches and progress indicators; check, radio, switch, split, toggle, icon and busy buttons; segment and toggle groups; sliders, `Oito2AngleSlider`, `Oito2Rating`, `Oito2ColorPicker`, `Oito2Calendar` and `Oito2DatePicker`; and copy buttons.
- **Inputs and forms:** search, number, password (with a strength meter), PIN, date, time, tags, autocomplete and dropdown fields, `Oito2EditableLabel` and `Oito2FieldLabel`; `Oito2Form` with validation and an error summary, and `Oito2UnsavedChangesGuard`.
- **Collections:** pure-Dart list, tree, selection and paged list models; `Oito2ListBox`, `Oito2VirtualList`, `Oito2TreeView` (branches loaded on demand, check states and tree grid columns) and `Oito2DataTable` (sorting, and resizing, hiding, moving and pinning columns), with keyboard navigation, type-ahead and drag reordering; `Oito2JsonTreeView`, `Oito2PropertyList` and `Oito2WeekScheduleGrid`.
- **Overlays and feedback:** `Oito2Popover`, `Oito2HoverCard`, sheets, `Oito2Toaster`, context menus, `Oito2Tour`, `Oito2Alert` and `Oito2AlertStack`, `Oito2StatusPill`, `Oito2Skeleton`, `Oito2StatusPage`, `Oito2UsageBar` and `Oito2Sparkline`.
- **Keyboard:** `Oito2Shortcut`, `Oito2Command` and `Oito2Commands`, with key sequences; `showOito2CommandPalette` and `Oito2CommandSearchButton`; a shortcuts help; and `Oito2ShortcutRecorder`.
- **Text, icons and motion:** `Oito2Format` (byte sizes, compact numbers and relative times), `Oito2HighlightedText`, `Oito2Marquee` and timers; the Lucide icons as `LucideIcons`, freedesktop icon names and MIME type icons in `Oito2FreedesktopIcons`, and painted animated icons; desktop page transitions and `Oito2Swap`.
- **Accessibility:** keyboard focus rings, semantics and accessibility actions on lists, trees and movable widgets, 48-pixel touch targets (`Oito2TouchTarget`) and reduced motion.
- **Localization:** `Oito2Localizations` in English and Brazilian Portuguese.
