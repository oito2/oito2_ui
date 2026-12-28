# Focus

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

This document defines when an SDK shows where the keyboard focus is, and how: the keyboard modality, which items draw the focus ring and which show the focus only with the focus layer. The ring width is the token `size.focusBorderWidth`; the colors of the focus layer are in [Selection](schemes.md#selection).

These rules describe input handling and have no conformance vectors: an SDK checks them with its own widget tests.

## Keyboard modality

The keyboard modality says whether the user is moving through the interface with the keyboard. The focus ring shows only while it is on, so that a click does not leave a ring behind.

**Rules**

1. An SDK MUST keep a keyboard modality, on or off, for the app. It starts off.
2. The modality MUST turn on when the user presses a navigation key: Tab, Shift+Tab, an arrow key, Home, End, Page Up or Page Down, with or without other modifiers.
3. The modality MUST turn off when the user presses a pointer: a mouse button, a touch or a pen.
4. Moving the pointer, hovering and scrolling MUST NOT change the modality, so that a small movement of the mouse does not hide the ring in the middle of keyboard navigation. Other keys (letters, Enter, Space, Escape, modifiers on their own) do not change it either.
5. A text field that has the focus MUST show its focus border whatever the modality, because it holds the caret. The other rules of this document apply to every item that is not a text field.

## Focus ring

The focus ring is a border of `size.focusBorderWidth` (2 px) in `semantic.primaryText`, drawn around the focused item.

**Rules**

6. Collection items are these items, which the user moves through with the arrow keys inside one widget: menu items (of the menu bar, a dropdown menu, a context menu or an account switcher), the options of a select or an autocomplete field, the results of the command palette, and the items of a list, a tree or a virtual list, and the rows of a table.
7. Every other focusable item, a control or a navigation item, MUST draw the focus ring while the keyboard modality is on and MUST NOT draw it while it is off. This includes buttons, checkboxes, radio buttons, switches, sliders, the segments of a toggle group and of a segment group, tabs, the items of a sidebar and of a navigation bar or rail, chips and the chips of a choice chip bar, and the days of a calendar and the cells of a week schedule grid.
8. A collection item MUST NOT draw the focus ring when the scheme's `highContrast` is false; the focus layer (rule 10) shows where the focus is.
9. When the scheme's `highContrast` is true, a collection item MUST draw the focus ring while the keyboard modality is on, as in rule 7, because the focus layer alone stays close to the background (about 1.2:1).
10. While the keyboard modality is on, a focused collection item MUST be drawn with the focus layer of [Selection](schemes.md#selection) (rule 3 there): on `selection` when it is not selected, and on `focusedSelection` when it is selected. While the modality is off, it MUST be drawn as an item without the focus.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/foundation/focus_visibility.dart`, `Oito2FocusVisibility`
