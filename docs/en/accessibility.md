# Accessibility

🌐 **Language:** English · [Português](../pt-br/accessibility.md)

Accessibility is part of every component, not an option. The rules below apply to the components of every SDK and to the custom components of an app.

## Contrast

| Element | Normal | High contrast |
|---|---|---|
| Text, including placeholder and disabled-looking text that must be read | 4.5:1 | 7:1 |
| Meaningful non-text: field borders, icons, focus ring, the parts of a control | 3:1 | 4.5:1 |

- The schemes of the SDKs meet these targets on every surface; colors from the scheme keep them. A custom color MUST be checked with the [contrast rules](../../spec/color.md).
- **Never rely on color alone.** A status has an icon or a word; a selected item has a shape or weight change as well as a color; a chart has labels or patterns.

## Keyboard

Everything that works with a pointer MUST work with the keyboard.

- Tab and Shift+Tab move through the controls in reading order; arrow keys move inside a group (lists, trees, tabs, segmented controls, menus, radio groups).
- Enter or Space activates; Escape closes a menu, popover, dialog, sheet or hover card and returns the focus to where it was.
- The context menu opens with Shift+F10 or the menu key, as well as a secondary click or long press.
- Ctrl+K opens the command palette in the [frame and islands layout](layout.md#frame-and-islands); an app SHOULD list its shortcuts in it.
- Shortcuts use the platform's main modifier: Cmd on macOS and iOS, Ctrl elsewhere. Shortcuts with symbols, such as Ctrl+?, should work on the common keyboard layouts.

## Focus

- The focused control shows a **2 px ring** (`size.focusBorderWidth`) in the scheme's text-safe accent tone, only while the keyboard is used.
- The focus MUST never be lost: opening an overlay moves it inside; closing it brings it back to the control that opened it.
- Dialogs and modal sheets keep the focus inside them while open.

## Assistive technologies

- Every control exposes its **role, name, value and state** (checked, selected, expanded, disabled) to screen readers. An icon-only control gets a label with the words of its tooltip.
- A disabled control looks disabled and is announced as disabled.
- Changes the user did not cause directly, such as a toast, a sort order or a moved item, are announced. The [text catalog](../../spec/l10n.md) has the announcement texts (for example "Moved column Name to position 2 of 4").
- Decorative images and icons are hidden from assistive technologies.

## Targets

- With a pointer, every target is at least 24 × 24 px (`size.minPointerTarget`); with touch, at least 48 × 48 px (`size.minTouchTarget`), padding the control's hit area when it is smaller.
- Adjacent touch targets don't overlap.

## Motion and time

- When the system asks for **reduced motion**, components change state at once, without animation (see [Elevation and motion](elevation-and-motion.md)).
- Nothing that carries information disappears on a timer the user cannot pause: a toast's timer stops while the pointer or the focus is on it, and a toast that is still loading stays.
- Nothing flashes more than three times a second.

## Text

- Text follows the system **text scale**; layouts grow instead of clipping (see [Typography](typography.md#text-scale)).
- Every field has a visible label above it; a placeholder is a hint, never the label.
- Errors say what is wrong and how to fix it, next to the field, and are announced (see [Content](content.md)).
