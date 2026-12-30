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

- Tab and Shift+Tab move through the controls in reading order; arrow keys move inside a group (lists, trees, tabs, segment groups, menus, radio groups).
- Enter or Space activates; Escape closes a menu, popover, dialog, sheet or hover card and returns the focus to where it was.
- The context menu opens with Shift+F10 or the menu key, as well as a secondary click or long press.
- Mod+K opens the command palette in the [frame and islands layout](layout.md#frame-and-islands); an app SHOULD list its shortcuts in it.
- Shortcuts use the platform's main modifier: Cmd on macOS and iOS, Ctrl elsewhere. How a shortcut is written, matched and shown is in the [shortcut rules](../../spec/shortcuts.md).
- While a text field has focus, typing never triggers a shortcut: only shortcuts with Mod, Ctrl or Meta, and function keys (F1 to F12), run. Alt and AltGr type characters on many keyboards, so shortcuts with only Alt, or Ctrl and Alt, don't run there either ([Shortcut dispatch](../../spec/shortcuts.md#shortcut-dispatch)). Esc in a text field belongs to the field and to the overlay around it, never to an app shortcut.

## Default shortcuts

These shortcuts are reserved: an app MUST NOT give them another meaning. `Mod` is Cmd on macOS and iOS and Ctrl elsewhere. The SDK's controls handle Tab, Enter, Space and Esc themselves; the other actions run when the app has them, for example by registering the command palette and the shortcuts help as commands.

| Shortcut | Action |
|---|---|
| Tab, Shift+Tab | Next and previous control |
| Enter, Space | Activate the focused control |
| Esc | Close the menu, popover, dialog or sheet; cancel an edit |
| Shift+F10, menu key | Open the context menu |
| F2 | Rename the selected item, where items can be renamed |
| Mod+K | Open the command palette |
| F1, Mod+Shift+/ | Show the keyboard shortcuts (on US English and ABNT2 keyboards, Mod+Shift+/ is Mod with the `?` key) |

When an app has these actions, it SHOULD use these shortcuts:

| Shortcut | Action |
|---|---|
| Mod+Z, Mod+Shift+Z | Undo, redo |
| Mod+X, Mod+C, Mod+V | Cut, copy, paste |
| Mod+A | Select all |
| Mod+F | Find in the current view |
| Mod+N, Mod+O, Mod+S | New, open, save |
| Mod+P | Print |
| Mod+W | Close the tab, or the window when there are no tabs |
| Mod+Q | Quit (not on Windows, where Alt+F4 closes the window) |
| Mod+, | Settings |
| Mod+=, Mod+-, Mod+0 | Zoom in, zoom out, actual size |
| Alt+Left, Alt+Right | Back and forward (Mod+[ and Mod+] on macOS); with the focus on a list, a tree or a table header that can be reordered, Alt with the arrows moves the item or the column |
| Delete | Delete the selection (to the trash, with [Undo](user-workflow.md#undo-instead-of-asking)) |

- Where a shortcut differs by platform, the app declares one shortcut for each platform and registers the one of the current platform; the shortcut syntax has no per-platform form.
- Every shortcut is listed in the command palette and in the shortcuts help, next to its command.
- Single-key shortcuts and sequences, such as `G H`, are for apps used mostly with the keyboard; they never replace a shortcut with a modifier.

## Focus

- The focused control shows a **2 px ring** (`size.focusBorderWidth`) in the scheme's text-safe accent tone, only while the keyboard is used: a navigation key (Tab, the arrows, Home, End, Page Up, Page Down) turns the ring on and a click or a touch turns it off; moving the mouse does not.
- A text field shows its focus border also when it was focused with a click, because it holds the caret.
- **Collection items** (menu items, options of a select, results of the command palette, items of lists and trees, table rows) show the focus only with the focus layer, without the ring. Controls and navigation (buttons, toggle and segment groups, tabs, sidebar, rail, chips, calendar days) keep the ring. In high contrast, collection items draw the ring too.
- The focus MUST NOT be lost: opening an overlay moves it inside; closing it brings it back to the control that opened it.
- Dialogs and modal sheets keep the focus inside them while open.

The exact rules: [Focus](../../spec/focus.md).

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
- Errors say what is wrong and how to fix it, next to the field, and are announced (see [Content](content.md)). They show when the user leaves the field or submits the form, never while the user first types; submitting with errors moves the focus to the first one ([Validation](../../spec/forms.md#validation)).
