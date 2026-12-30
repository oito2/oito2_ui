# Adaptive components

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules say how each component changes when it has little room: which ones take another form, at which width, and what the others do when their content does not fit. The navigation, the master-detail page and the panes have their own rules in [Layout](layout.md), and the guidelines show the whole picture ([Adaptation](../docs/en/adaptation.md)).

## Component forms

Some components have two forms, and pick one by the width and the input.

Vectors: [conformance/adaptation/component-form.json](../conformance/adaptation/component-form.json)

**Input**

- `component`: one of the components of the table below.
- `width`: the width of the area the table names, in logical pixels.
- `usesTouchInput`: whether the primary input is touch ([Platform flags](platform.md#platform-flags)).

The `constants` of the suite are the limits, each with the name and the value of its `layout.*` token.

**Output**

- `expected`: the form the component takes.

**Rules**

1. The form MUST be the one of this table:

   | `component` | Width of | With little room | Otherwise | Little room is |
   |---|---|---|---|---|
   | `menuBar` | The window | `button`: one menu button with the menus as submenus | `bar`: the text menus | Touch input, or below `compactBreakpoint` (600) |
   | `headerBar` | The window | `split`: the widgets at the end, the search and the menu button move to a bar at the bottom | `single`: everything in the bar | Touch input and below `compactBreakpoint` (600) |
   | `sidebar` | The window | `drawer`: over the content, opened by the sidebar button | `inline`: beside the content, whole or collapsed | Touch input, or below `drawerBreakpoint` (620) |
   | `shortcutsHelp` | The component | `oneColumn` | `twoColumns` | Below `compactBreakpoint` (600) |
   | `pagination` | The component | `counter`: the previous and next buttons around the text `pageOf` | `pages`: the [page buttons](widgets.md#pagination-items) | Below `paginationCompactWidth` (420), or when the page buttons do not fit (rule 8) |
   | `propertyList` | The component | `stacked`: each label above its value | `columns`: labels and values side by side | Below `propertyListStackedWidth` (360) |
   | `commandSearch` | The room left for it | `icon`: a search icon button | `field`: the field look-alike | Touch input, or below `commandSearchMinWidth` (160) |
   | `accountSwitcher` | The component | `avatar`: the avatar, with the count as a badge and the name as a tooltip | `full`: the avatar, the name and the details | Below `accountSwitcherCompactWidth` (160) |

2. The width of the window is the one of its content, without the borders. A component that measures itself MUST use the width it is given, so it also adapts inside a pane or a dialog.
3. The limits are logical pixels and MUST NOT grow with the text scale.
4. An app MAY force a form, or change a limit where the SDK lets it.
5. Changing form MUST keep the state of the component: the page, the selection, the open section, the values. The focus SHOULD go to the matching control of the new form when the one that had it is gone.
6. What a form leaves out MUST stay within reach: in a menu, a tooltip, a drawer or a bar at the bottom.
7. A drawer is `layout.drawerWidth` (280) wide. Choosing a destination in it MUST close it, and so do Escape and a click outside; the focus then returns to the button that opened it. When the window gets wide enough, the drawer closes and the sidebar comes back as the user left it, whole or collapsed.
8. From 420 pixels up, a pagination MUST still take the form `counter` when its page buttons do not fit on one row, as with touch targets, large page numbers or a larger text scale. The suite only has cases where they fit.

Reference implementation: oito2_ui_flutter, in `packages/oito2_ui/lib/src/`: `widgets/menu_bar.dart`, `window/header_bar.dart`, `shortcuts/shortcuts_help.dart`, `widgets/pagination.dart`, `widgets/property_list.dart`, `widgets/command_search.dart` and `widgets/account_switcher.dart`; the drawer is in the shell of its showcase, `example/lib/src/showcase_shell.dart`

## Sheet size

Vectors: [conformance/adaptation/sheet-size.json](../conformance/adaptation/sheet-size.json)

**Input**

- `windowWidth` and `windowHeight`: the size of the window.
- `side`: `side` for a sheet at the start or the end, `bottom` for one at the bottom.
- `size`: optional; the width the app gives a side sheet. Without it, `sheetWidth` of the suite's `constants` (360, the token `layout.sheetWidth`).

**Output**

- `expected`: `width`, the width of the sheet, and `maxHeight`, the height it may reach.

**Rules**

1. A side sheet MUST be `size` wide, but leave at least `sheetMinMargin` (48, the token `layout.sheetMinMargin`) of the page in view, so there is always a place to click outside it. Its height is the one of the window.
2. A bottom sheet MUST be as wide as the window, up to `sheetMaxWidth` (640, the token `layout.sheetMaxWidth`), and centered. It is as tall as its content, up to 90% of the window; beyond that, the content scrolls.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/sheet.dart`, `showOito2Sheet`

## Panels over the page

These rules have no vectors.

**Rules**

1. A panel over the page MUST NOT be wider than its token, nor than the window less `spacing.sm` (8) on each side:

   | Panel | Largest width |
   |---|---|
   | Popover | `layout.popoverMaxWidth` (360) |
   | Hover card | `layout.hoverCardMaxWidth` (320) |
   | Tour card | `layout.tourCardMaxWidth` (320); its position is in [Tour card](widgets.md#tour-card) |
   | Toast | `layout.toastMaxWidth` (420) |
   | Command palette | `layout.commandPaletteMaxWidth` (560) |
   | Shortcuts help | `layout.shortcutsHelpMaxWidth` (760) |

   The app MAY give a popover, a hover card or a toast another largest width.
2. In a window narrower than `layout.compactBreakpoint` (600), the command palette and the shortcuts help MUST take the width of the window less `spacing.md` (12) on each side.
3. A panel anchored to a control MUST open on the opposite side when it does not fit on the preferred one, and MUST move along the control to stay inside the window.
4. A panel taller than the room it has MUST scroll its content, and the buttons of a dialog MUST stay in view.
5. A floating panel MUST stay within reach when the window shrinks: it moves, and then shrinks to its smallest size, to stay inside.

## Content that does not fit

These rules have no vectors.

**Rules**

1. A component MUST NOT draw outside its area nor cut a control. When its content does not fit, it does what this table says:

   | Component | Behavior |
   |---|---|
   | Tabs and choice chips | They keep their own width and [scroll sideways](layout.md#sideways-scrolling), with a shadow at the end that has more. Tabs that share the width of the bar cut their label with an ellipsis |
   | Vertical tabs, sidebar, navigation rail | The items scroll; the header and the footer stay |
   | Breadcrumb | The middle segments go to a menu ([Breadcrumb collapse](widgets.md#breadcrumb-collapse)) |
   | Data table, tree with columns | The columns keep their smallest width and scroll sideways together with the header; the pinned columns stay |
   | Week schedule grid | The cells get narrower, down to 16 pixels, and then the grid scrolls sideways; the days stay in view. The header leaves out the hours whose text would touch the next one |
   | Page indicator | The dots get closer, and then become the text `pageCounter` |
   | Steps in a row | They share the width; the title and the description take up to two lines and then end with an ellipsis |
   | Preferences row | The control goes below the title |
   | Status page | The content is centered, up to `layout.statusPageMaxWidth` (480) wide, and scrolls when it is taller than the page |
   | Status bar | The details at the end take up to half of the bar, and the texts end with an ellipsis |

2. A text cut with an ellipsis SHOULD show whole in a tooltip.
3. A component MUST bring the item that takes the focus into view, and SHOULD do the same with the selected tab, chip or destination when it changes.
4. These behaviors MUST also hold with a larger text scale, which leaves less room at the same width.
