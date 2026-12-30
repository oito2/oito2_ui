# Spacing and sizes

🌐 **Language:** English · [Português](../pt-br/spacing.md)

Values: [`spacing`, `density` and `size` tokens](tokens.md#spacing).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-shape-spacing-dark.svg">
  <img alt="Corner radius of each step at the three roundness levels, and spacing of each step at the three densities" src="../img/guide-shape-spacing-light.svg" width="100%">
</picture>

## Grid

Spacing and positions sit on a **4 px grid**: they are multiples of 4, with 2 px as the only finer step (hairline gaps, the focus ring). Most sizes are multiples of 4 too. The exceptions come from the platforms and from type: the status bar (26 px), the linear progress bar (6 px), the Windows window buttons (46 px wide), font sizes and line heights (such as 13, 15, 18 and 22 px) and 1 px dividers and outlines.

## Spacing and density

There are two kinds of spacing:

| Kind | Tokens | Use |
|---|---|---|
| **Density spacing** | `density.<density>.xs` … `xxxl` | The inner spacing of components and layouts: paddings, gaps between items. It follows the density |
| **Fixed spacing** | `spacing.xxs` … `xxxl`, `spacing.page` | Spacing that must not change with the density, such as the gap between an icon and its label. `spacing.page` (20 px) is the default padding around page content |

The user picks one of three densities, from the COSMIC desktop:

| Step | Compact | Standard (default) | Spacious |
|---|---|---|---|
| `xs` | 4 | 4 | 8 |
| `sm` | 4 | 8 | 12 |
| `md` | 8 | 12 | 16 |
| `lg` | 8 | 16 | 24 |
| `xl` | 16 | 24 | 32 |
| `xxl` | 24 | 32 | 48 |
| `xxxl` | 32 | 48 | 64 |

- The density changes **only spacing**: never radii, font sizes or control heights.
- The default is **standard**; on COSMIC the density follows the system, and on touch platforms it is always standard.
- A component padding given explicitly by the app stays fixed; otherwise it follows the density.
- Items in dialogs, sheets and menus are inset with fixed spacing, `spacing.md` and `spacing.xs`; see [Dialogs and sheets](layout.md#dialogs-and-sheets).

## Sizes

| Size | Token | Value |
|---|---|---|
| Control height: buttons, single-line fields, list and table rows | `size.buttonHeight`, `size.touchButtonHeight` | 40 px, with pointer and with touch |
| Items inside a title bar (pointer) | `size.titleBarItemHeight` | 32 px |
| Title bar | `size.titleBarHeight` | 40 px |
| Status bar | `size.statusBarHeight` | 26 px |
| Icon in a control | `size.iconSize`, `size.iconSizeLarge` | 16 px with pointer, 20 px with touch |
| Icon of a navigation destination | `size.iconSizeLarge`, `size.iconSizeTouch` | 20 px with pointer, 24 px with touch |
| Linear progress bar | `size.progressHeight` | 6 px |
| Focus ring | `size.focusBorderWidth` | 2 px |
| Window buttons | `size.windowControlSize`, `size.windowsWindowControlWidth` | 24 px; 46 px wide on Windows |
| Minimum target | `size.minPointerTarget`, `size.minTouchTarget` | 24 px with pointer, 48 × 48 px with touch |
| Navigation rail | `layout.railWidth`, `layout.railWidthLabelled`, `layout.railWidthExpanded` | 64 px with icons only, 88 px with labels below, 240 px extended |
| Sidebar | `layout.sidebarWidth`, `layout.sidebarWidthCollapsed` | 220 px, 56 px collapsed |
| Sidebar item | `layout.sidebarItemHeight`, `size.minTouchTarget` | 36 px with pointer, 48 px with touch |
| Master and detail | `layout.masterDetailBreakpoint`, `layout.masterPaneSize`, `layout.minPaneSize`, `layout.minPageSize` | Side by side from 620 px; list 280 px, at least 180 px, page at least 320 px |
| Pane divider moved with the keyboard | `layout.paneResizeStep` | 16 px per arrow key press |
| Compact window | `layout.compactBreakpoint` | Below 600 px |
| Sidebar as a drawer | `layout.drawerBreakpoint`, `layout.drawerWidth` | Below 620 px and on touch; 280 px wide |
| Sheets | `layout.sheetWidth`, `layout.sheetMaxWidth`, `layout.sheetMinMargin` | Side sheet 360 px, leaving at least 48 px of the page; bottom sheet up to 640 px |
| Edge of a table column moved with the keyboard | `layout.columnResizeStep` | 8 px per arrow key press |

- Every single-line field has the control height, including the tags field.
- A field's label sits **above the field, outside its border**, in the `labelLarge` style with a gap of the density's `xs` spacing (4 px at the standard density); it never floats on the border.
- Rows of lists, trees and tables take the control height unless a component needs more, so a list keeps the rhythm of the buttons around it. The sidebar is the exception: its items are 36 px high with a pointer (`layout.sidebarItemHeight`), so a long navigation fits without scrolling.
