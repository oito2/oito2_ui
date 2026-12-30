# Layout

🌐 **Language:** English · [Português](../pt-br/layout.md)

## Frame and islands

The recommended layout of an OITO2 app puts the content on **islands over a frame**. It is not mandatory, and the components work in any layout, but apps that use it look like one family. The SDKs give the pieces; the app arranges them. A ready-made app skeleton is a separate project, planned after OITO2 UI 1.0.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-layout-dark.svg">
  <img alt="The frame and islands layout: bar, sidebar, content island, context panel and status bar" src="../img/guide-layout-light.svg" width="100%">
</picture>

| Piece | Rules |
|---|---|
| **Frame** | The window background behind everything, in the scheme's `frame` color: grayer than the islands in a light scheme, darker than them in a dark one |
| **Bar** | Full width, on the frame color, 40 px high (`size.titleBarHeight`). From the start side: the button that collapses the sidebar, the classic text menu (File, Edit, View…), the search field in the middle that opens the command palette (with the Ctrl+K hint), then actions and the window buttons as icons. No window title |
| **Sidebar** | On the frame, with no card and no transparency. 220 px wide (`layout.sidebarWidth`), 56 px collapsed (`layout.sidebarWidthCollapsed`). Top: the brand or workspace; actions as items (search, new); sections with a small title, collapsible and with an optional "+"; optional counters and badges; items 36 px high with a pointer (`layout.sidebarItemHeight`) and 48 px with touch; the selected item on `chrome.selection` with `chrome.onSelection` text (see [Color](color.md#window-surfaces)); dividers between groups; a fixed footer (settings, trash) |
| **Content island** | A card with the `island` color and the `s` radius, apart from the frame by the `density.*.sm` gap. In high contrast it has a 1 px border in `chrome.islandOutline` |
| **Page header** | Inside the island: a large title with a subtitle (a date, a count); on the end side, pill controls (today, ‹ ›, filter, view switch). Back and forward buttons and the breadcrumb, when there are any, also go inside the island |
| **Context panel** | Optional, on the end side, 260 to 280 px, also an island; collapsible |
| **Status bar** | Optional, along the bottom, 26 px high (`size.statusBarHeight`), on the frame color: state on the start side, details (position, counts) on the end side |

Tags and states inside islands are soft colored pills. Toasts float over the content.

## Panes

- **Master and detail:** a list next to the page of the selected item. The list pane starts at 280 px (`layout.masterPaneSize`), never gets narrower than 180 px (`layout.minPaneSize`), and always leaves at least 320 px for the page (`layout.minPageSize`). Below 620 px (`layout.masterDetailBreakpoint`) of available width the list fills the area and opening an item pushes its page. The exact rules are [Master-detail](../../spec/layout.md#master-detail) and [Pane size](../../spec/layout.md#pane-size).
- **Split panes:** two or more panes with a draggable 1 px divider. A focused divider moves with the arrow keys (16 px a step); Enter, Space or a double click collapses and restores a collapsible pane. A collapsed pane keeps its state and size.
- **Tables:** columns are fixed or flexible with a minimum width. When the columns don't fit, the table scrolls sideways instead of squeezing the cells. A resizable column is never narrower than 32 px, and its focused edge moves with the arrow keys (8 px a step). The user may hide and move columns where the app allows it, from the menu of the header ([Table columns](../../spec/widgets.md#table-columns)).

## Window decorations

A desktop window is decorated either by the app (**client-side**, CSD) or by the system (**server-side**, SSD). By default the choice is automatic, so the app looks like the other apps of the desktop:

| Platform or desktop | Automatic decoration |
|---|---|
| Windows, macOS | Client-side (on macOS the native buttons stay, over the app's bar) |
| GNOME, COSMIC, KDE Plasma, Budgie, Pantheon | Client-side |
| Cinnamon, Xfce, MATE, LXQt, Unity, tiling window managers, unknown desktops | Server-side |

- The user MAY switch between automatic, client-side and server-side in the app's appearance settings; the choice wins over the detection.
- With client-side decorations the bar holds the window buttons, in the system's button layout and style, and moves the window when dragged.
- With server-side decorations **the bar stays**, without the window buttons, as a toolbar below the system title bar.

The exact rules are in [Window](../../spec/window.md).

## Dialogs and sheets

- A dialog is centered, with the `m` radius, and its actions at the bottom end: the primary action last. It MAY have a dialog title bar with a close button; a confirmation, such as the unsaved changes dialog, has only its title and message.
- A sheet slides in from the start, end or bottom edge for a task that needs more room than a dialog, or for a panel that stays beside the page.
- Use a popover, not a dialog, for a short form or a picker anchored to a control.
- **Item insets:** items listed in a dialog or a sheet, such as the results of the command palette, are inset `spacing.md` (12 px) from both sides and use the `s` radius, aligned with the search field above them. Menu items are inset `spacing.xs` (4 px) with the `s` radius, so that the menu does not get too wide. The hover, focus and selection backgrounds never touch the edge of the surface.
