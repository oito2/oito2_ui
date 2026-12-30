# Adaptation

🌐 **Language:** English · [Português](../pt-br/adaptation.md)

One layout serves a phone, a tablet and a desktop window. Components adapt to the **space they are given** and to the **primary input** of the platform, not to the screen size.

## Pointer and touch

The primary input comes from the platform: touch on Android and iOS (natively or in a browser), pointer on Linux, Windows and macOS (natively or in a browser).

| | Pointer | Touch |
|---|---|---|
| Control height | 40 px; 32 px inside a title bar | 40 px |
| Icons in controls | 16 px | 20 px |
| Navigation icons | 20 px (`size.iconSizeLarge`) | 24 px (`size.iconSizeTouch`) |
| Inner spacing | The density the user or system picks | Always standard |
| Target | The control itself, at least 24 px | At least 48 × 48 px around the control ([Tap target](../../spec/layout.md#tap-target)) |
| Hover | Hover states and hover cards | No hover; hover cards open on a long press |

## Widths

Each component measures its own width, so it also adapts inside a split pane or a dialog. The navigation follows the [Navigation style](../../spec/layout.md#navigation-style) rule.

| Available width | Navigation (pointer) | Navigation (touch) |
|---|---|---|
| Below 600 px | Compact rail, 64 px (`layout.railWidth`): icons, labels as tooltips | Bottom navigation bar (with a single destination, the compact rail) |
| From 600 px | Labelled rail, 88 px (`layout.railWidthLabelled`): small labels below the icons | Labelled rail |
| From an app-chosen width (none by default) | Extended rail, 240 px (`layout.railWidthExpanded`): labels beside the icons | Extended rail |

In the [frame and islands layout](layout.md#frame-and-islands), narrow windows and touch change the pieces:

| Piece | Narrow window or touch |
|---|---|
| Sidebar | A drawer over the content, 280 px wide (`layout.drawerWidth`), opened by the sidebar button (below 620 px, `layout.drawerBreakpoint`, and on touch) |
| Text menu | One menu button (below 600 px, `layout.compactBreakpoint`, and on touch) |
| Command search | A search icon button (on touch, or when there is little room) |
| Content island | Fills the width |
| Context panel | A sheet, or hidden |
| Status bar | Hidden |
| Master and detail | Stacked below 620 px (`layout.masterDetailBreakpoint`): the list, then the item's page |

A narrow window here is one below 620 px, the width at which the sidebar and the master-detail page change together.

The other components change on their own:

| Component | With little room |
|---|---|
| Header bar | On touch, below 600 px (`layout.compactBreakpoint`), the actions at the end move to a bar at the bottom, within reach of the thumb |
| Pagination | Below 420 px (`layout.paginationCompactWidth`), or when the page buttons do not fit, "Page 3 of 10" between the previous and next buttons |
| Property list | Below 360 px (`layout.propertyListStackedWidth`), each label above its value |
| Account switcher | Below 160 px (`layout.accountSwitcherCompactWidth`), only the avatar |
| Shortcuts help | Below 600 px (`layout.compactBreakpoint`), one column |
| Command palette, shortcuts help | Below 600 px, the width of the window less 12 px on each side |
| Side sheet | 360 px (`layout.sheetWidth`), always with at least 48 px of the page in view (`layout.sheetMinMargin`) |
| Bottom sheet | The width of the window, up to 640 px (`layout.sheetMaxWidth`), and up to 90% of its height |
| Tabs, chips, tables | They scroll sideways; nothing is squeezed or cut |

- Changing form keeps the state: the page, the selection and the values stay, and what a form leaves out stays within reach in a menu, a tooltip or a drawer.
- Test each page at 360, 600, 620 and 1200 px, and at the largest text scale.

The exact rules, with the other components: [Adaptive components](../../spec/adaptation.md).

## Desktop integration

An OITO2 app reads the system settings and keeps them in sync while it runs:

| Setting | Source |
|---|---|
| Light or dark style, high contrast | The system preference |
| Accent color | The system accent, only when the app or the user turns it on (off by default) |
| Roundness and density | COSMIC; elsewhere the defaults (round, standard) |
| Window button layout and style | The desktop's settings (GNOME, KDE, Xfce, Cinnamon, MATE…); Windows and macOS conventions |
| Reduced motion, text scale | The system accessibility preferences |

- The **user's choices in the app win** over the system: an app SHOULD offer an appearance panel with style, contrast, accent, roundness, density and window decoration, where each one can also follow the system.
- The detection and the sources are specified in [Platform and system settings](../../spec/platform.md).

## Reading direction

Layouts mirror in right-to-left languages: "start" and "end" replace left and right, navigation sits at the start side, and directional icons (chevrons, back, forward) point along the reading direction.
