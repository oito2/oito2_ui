# Layout

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules decide how the adaptive pieces of an app change with the window width and the input: the size of tap targets, the navigation, the master-detail page, resizable panes and areas that scroll sideways. How the other components change with the width is in [Adaptive components](adaptation.md). Widths are logical pixels of the area the piece is laid out in, not of the screen. How to compose a whole window is in the guidelines ([Layout](../docs/en/layout.md) and [Adaptation](../docs/en/adaptation.md)).

Whether the input is touch is the `usesTouchInput` flag of [Platform flags](platform.md#platform-flags). Numbers in these vectors are compared exactly.

## Tap target

With touch input, a control smaller than a fingertip gets a larger area that responds to taps, while it keeps its size on screen.

Vectors: [conformance/layout/tap-target.json](../conformance/layout/tap-target.json)

**Input**

- `width` and `height`: the size of the control as drawn.
- `usesTouchInput`: whether the primary input is touch.

**Output**

- `expected`: an object with the `width` and `height` of the area that responds to a tap or a click.

**Rules**

1. With touch input, each side of the area MUST be the larger of the control's side and `minTouchTarget` (48, the token `size.minTouchTarget`), and the area MUST be centered on the control. The control's drawn size does not change.
2. With pointer input, the area MUST be the control itself. Controls are designed at least `size.minPointerTarget` (24) on each side, so no padding is needed.
3. The enlarged areas of adjacent controls SHOULD NOT overlap; where they would, the controls SHOULD be spaced further apart.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/theme/theme_data.dart` (padded tap targets with touch input) and `packages/oito2_ui/lib/src/widgets/widget_helpers.dart`, `padsTapTargets`

## Navigation style

An app's top-level destinations are shown as a bottom bar, a compact rail of icons, a rail with labels under the icons or an extended rail with labels beside them, chosen from the width and the input. The three rails are `layout.railWidth`, `layout.railWidthLabelled` and `layout.railWidthExpanded` wide.

Vectors: [conformance/layout/navigation-style.json](../conformance/layout/navigation-style.json)

**Input**

- `width`: the width of the navigation page.
- `usesTouchInput`: whether the primary input is touch.
- `destinations`: the number of destinations, at least 1.
- `compactBreakpoint`: optional; the width below which the navigation is compact. Without it, `compactBreakpoint` of the suite's `constants`: 600, the token `layout.compactBreakpoint`.
- `extendedBreakpoint`: optional; the width from which the rail is extended. Without it, the rail is never extended on its own.
- `style`: optional; a style the app forces: `compact`, `labelled` or `labelledExtended`.

**Output**

- `expected`: `bottomBar`, `compact`, `labelled` or `labelledExtended`.

**Rules**

1. When `style` is given, the result MUST be `style`, at every width and with every input.
2. Otherwise, with touch input, a width below `compactBreakpoint` and two or more destinations, the result MUST be `bottomBar`. A single destination is never a bottom bar.
3. Otherwise, below `compactBreakpoint`, the result MUST be `compact`.
4. Otherwise, when `extendedBreakpoint` is given and the width is at least `extendedBreakpoint`, the result MUST be `labelledExtended`.
5. Otherwise the result MUST be `labelled`.
6. With the bottom bar, the leading and trailing items of the rail (such as a menu button) SHOULD move to the title bar of the page.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/navigation_page.dart`, `Oito2NavigationPage`

## Master-detail

A master-detail page shows a list (the master) and the selected item (the detail): side by side when there is room, one at a time when there is not.

Vectors: [conformance/layout/master-detail.json](../conformance/layout/master-detail.json)

**Input**

- `width`: the width of the page.
- `breakpoint`: optional; the width from which the master shows beside the detail. Without it, `breakpoint` of the suite's `constants`: 620, the token `layout.masterDetailBreakpoint`.

**Output**

- `expected`: `wide` (master beside detail) or `narrow` (one at a time).

**Rules**

1. The result MUST be `wide` when the width is at least `breakpoint`, and `narrow` otherwise.
2. In the wide layout, the master MUST be a resizable pane at the start, with the [pane size](#pane-size) rule and the defaults `size` 280, `minPaneSize` 180 and `minPageSize` 320: the tokens `layout.masterPaneSize`, `layout.minPaneSize` and `layout.minPageSize`.
3. In the narrow layout, the master MUST fill the page; selecting an item MUST open its detail over the master with a way back, and going back MUST return to the master and clear the selection.
4. Changing between the layouts MUST keep the selected item.
5. When the shown detail has unsaved changes, selecting another item SHOULD ask first, as for any [unsaved change](../docs/en/user-workflow.md#unsaved-changes).

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/master_detail.dart`, `Oito2MasterDetailPage`

## Pane size

A paned view splits its area between a resizable pane and the page beside it. The pane keeps the size the user gave it, within limits that leave room for both.

Vectors: [conformance/layout/pane-size.json](../conformance/layout/pane-size.json)

**Input**

- `available`: the size of the paned view along the split.
- `size`: the requested pane size: the initial size, or the size the user dragged it to.
- `minPaneSize`: the smallest pane size.
- `minPageSize`: the smallest size left for the page.

**Output**

- `expected`: the pane size shown.

**Rules**

1. The pane size MUST be `size` clamped between `minPaneSize` and the larger of `minPaneSize` and `available − minPageSize`. When the view is too small for both minimums, the pane keeps `minPaneSize` and the page gets what is left.
2. The requested size MUST be kept while the window is resized, so the pane returns to it when there is room again.
3. The divider MUST be movable with the pointer, as in [Dragging a divider](#dragging-a-divider), and, when focused, with the arrow keys, by 16 pixels per press, the token `layout.paneResizeStep`.
4. When the app lets the user collapse the pane, dragging the divider below half of `minPaneSize` MUST collapse it and dragging it back past that point MUST expand it; shrinking it with the arrow keys when it is already at `minPaneSize` MUST collapse it; and a double click, Enter or Space on the divider MUST collapse or expand it.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/paned_view.dart`, `Oito2PanedView`

## Dragging a divider

A divider follows the pointer: when it stops at a limit and the pointer goes on, it stays there until the pointer comes back to it. This rule holds for the divider of a paned view, the dividers of a splitter and the edge of a resizable table column.

Vectors: [conformance/layout/divider-drag.json](../conformance/layout/divider-drag.json)

**Input**

- `size`: the size of the pane or the column when the drag starts, as it is shown.
- `min`: the smallest size.
- `max`: the largest size, or null when there is none, as in a table column.
- `moves`: the movements of the pointer since the last event, in order, positive when they make the pane or the column larger.

**Output**

- `expected`: the size after each movement.

**Rules**

1. The size after each movement MUST be `size` plus the sum of the movements so far, clamped between `min` and `max`. The clamped size MUST NOT be the start of the next movement.
2. A drag therefore gives the same size however the toolkit splits the movement into events.
3. A new drag MUST start from the size shown.
4. In a splitter, `min` and `max` come from the limits of both panes beside the divider: the room one pane gains is the room the other loses.
5. Where the pane can collapse, the collapse rule of [Pane size](#pane-size) uses the size before the clamp.

## Sideways scrolling

An area that scrolls only sideways, such as a strip of tabs or chips, may turn the vertical wheel of a mouse into sideways movement. This rule has no vectors: each SDK checks it with widget tests.

**Rules**

1. The area MUST take a vertical wheel movement only when it can still move in that direction. At its end, or when its content fits, it MUST leave the movement to the scrollable area around it, so the page goes on scrolling.
2. When the movement is larger than the room left, the area MUST move to its end and take the whole movement.
3. A movement that is mostly sideways, as from a touchpad, always scrolls the area itself.
