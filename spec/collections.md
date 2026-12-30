# Lists and collections

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules hold in every widget that shows a collection of items the user moves through: list boxes, virtual lists, trees, the options of a select, menus and table rows, where the widget has the feature the rule is about. How a collection shows the focus and the selection is in [Focus](focus.md) and [Selection](schemes.md#selection).

## Grouped items

Items may belong to groups, each shown under its name. An app may give the items of a group apart from each other; the list still shows each group once.

Vectors: [conformance/collections/group-order.json](../conformance/collections/group-order.json)

**Input**

- `groups`: the group name of each item, in the order the app gives the items, or null for an item without a group.

**Output**

- `expected`: the indexes of the items, in the order the list shows them.

**Rules**

1. The items of a group MUST be together, in the order the app gives them.
2. The groups MUST follow the order in which each one first appears. They are not sorted, and their names are compared exactly.
3. The items without a group MUST be treated as one more group, which has no name to show.
4. The arrow keys, Home, End, Page Up, Page Down, the search by typing and the selection of a range MUST follow the order shown, not the order the app gives the items.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/collections/list_collection.dart`, `Oito2ListCollection`

## Moving by pages

Page Up and Page Down move the active row of a list by as many rows as the view shows, less one, so the user keeps a row in sight as a reference.

Vectors: [conformance/collections/page-move.json](../conformance/collections/page-move.json)

**Input**

- `viewport`: the height of the view of the list.
- `rowHeight`: the height of a row, above 0. In a list with rows of different heights, it is the height the list estimates for a row.
- `count`: the number of rows.
- `disabled`: the indexes of the disabled rows.
- `active`: the index of the active row, or null when there is none.
- `direction`: `down` for Page Down, `up` for Page Up.

**Output**

- `expected`: the index of the row that becomes active, or null when no row is enabled.

**Rules**

1. The key MUST move by `floor(viewport / rowHeight) - 1` rows, and by at least one.
2. Only enabled rows count, and only they become active.
3. The move MUST stop at the first or the last enabled row. When no enabled row follows in that direction, the active row stays.
4. Without an active row, both keys MUST activate the first enabled row. This happens when the active row left the list; a list that takes the focus without an active row SHOULD make the first selected row active, or else the first enabled one, before any key.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/virtual_list.dart`, `Oito2VirtualList`

## Double click

A double click on an item activates it, such as to open a file. Its first click is also a click, and selects as any other. This rule has no vectors: each SDK checks it with widget tests.

**Rules**

1. The first click MUST take effect at once, without waiting for a second one.
2. The second click of a double click MUST activate the item and MUST NOT toggle its selection, with or without a modifier key.
3. In a list with selection, the activated item MUST end selected: when the first click deselected it, the second one selects it again. The selection of the other items stays as the first click left it.
4. Two clicks too far apart in time or place to be a double click are two single clicks. The SDK takes these limits from the system or from its toolkit.

## Loading by pages

A list may load its items page by page as the user scrolls. These rules have no vectors: each SDK checks them with its own tests.

**Rules**

1. The list MUST ask for the next page when the end of its content is at most 200 pixels beyond the end of the view. An SDK MAY let the app change this distance.
2. The list MUST NOT ask for a page while another one loads, when there are no more pages, or after a load that failed; after a failure, only the user or the app tries again.
3. Loading the first page again, or changing the filter or a sort order the source applies, MUST replace a load in progress, whose result is then ignored.
4. While a page loads, the list MUST show a loading row after the last item.
5. When a load fails, the items already shown MUST stay, followed by a row with the text `loadFailed` and a `retry` button. This includes a first page that fails after the filter or the order changed, although the items shown are then the ones of the last load that succeeded.
6. When the first page fails, the paging MUST start over: the retry loads the first page, with the current filter and order, and never a further page of the previous load.
7. When a further page fails, the retry MUST load that same page.
8. The loading and the failure MUST be announced to assistive technologies.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/collections/async_list_controller.dart`, `Oito2AsyncListController`

## Reordering

A list may let the user move its items. The app keeps the order: the list tells it where the item goes.

Vectors: [conformance/collections/reorder.json](../conformance/collections/reorder.json)

**Input**

- `count`: the number of items.
- `from`: the index of the item that moves.
- `gap`: the gap it is dropped in, from 0, before the first item, to `count`, after the last one, counted with the item still in its place.

**Output**

- `expected`: the index of the item after the move, or null when it stays where it was.

**Rules**

1. The new index MUST be `gap`, or `gap - 1` when `gap` is above `from`. Both gaps beside the item leave it in place, and the app MUST NOT be told of a move.
2. While an item is dragged, the gap MUST be the one nearest to the pointer: before the row under it in its first half, after it in the second. A line shows the gap, except where the item would stay in place. Outside the list, there is no drop.
3. With a mouse, a drag starts after the pointer moves 6 pixels with the button down, so a click stays a click. With touch, it starts after a long press (`motion.delay.longPress`), so a swipe still scrolls; on a drag handle, it starts at once.
4. While the pointer is within 32 pixels of an edge of the list, the list MUST scroll toward that edge. Escape MUST cancel the drag.
5. Alt+Up and Alt+Down MUST move the active item by one place, keep it active and bring it into view. At the ends they do nothing.
6. A move by the keyboard MUST be announced with the text `movedToPosition`. Assistive technologies MUST also get the actions `moveUp` and `moveDown`, only for the ways the item can go.
7. A disabled item MUST NOT be moved. A list that shows more than one group MUST NOT offer to reorder.

In a tree, whose rows also change level, there are no vectors:

8. In the first quarter of the row of a branch, the drop goes before it; in the last one, after it; between them, into it, as its last child. A leaf splits in halves, before and after. After an open branch, the drop goes in as its first child.
9. An item MUST NOT be dropped into itself or into one of its descendants. Dragging a selected item takes the whole selection, in the order of the tree.
10. Alt+Up and Alt+Down move the item among its siblings. Alt with the arrow that opens a branch moves it into the branch right before it, as the last child, and opens that branch; Alt with the arrow that closes a branch moves it out, right after its parent.
11. The move MUST be announced with `movedInto` or `movedToTopLevel`, or with `cantDropHere` when the app refuses it. The actions `indentItem` and `outdentItem` join the ones of rule 6.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/list_reorder.dart` and `packages/oito2_ui/lib/src/widgets/tree_drop.dart`
