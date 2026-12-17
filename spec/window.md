# Window

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY in this document are to be interpreted as described in RFC 2119.

A window button layout is an object `{leading, trailing}`: `leading` lists the window buttons placed before the title, `trailing` the ones placed after it, each in display order. A window button is `minimize`, `maximize` or `close`. In every layout produced by the parsers below, a button appears at most once across both lists.

## GNOME button layout

GNOME and the desktops derived from it (Budgie, Cinnamon, MATE, Pantheon and others that use the same setting) store the order and side of the window buttons in a `button-layout` string such as `appmenu:minimize,maximize,close`. This rule turns that string into a window button layout.

Vectors: [conformance/window/button-layout-gnome.json](../conformance/window/button-layout-gnome.json)

**Input**

- `value`: the `button-layout` string.

**Output**

A window button layout `{leading, trailing}`.

**Rules**

1. `value` MUST be split on every colon (`:`) into sides. The first side gives `leading`; the second side, when present, gives `trailing`. A third and any further sides MUST be ignored (`minimize:maximize:close` gives leading `minimize`, trailing `maximize`).
2. Without a colon, the whole value is the leading side and `trailing` is empty (`close` gives leading `close`).
3. Each side MUST be split on every comma (`,`) into names. Each name MUST have its leading and trailing whitespace removed and is then matched exactly, case-sensitively, against `minimize`, `maximize` and `close`.
4. Any other name MUST be ignored: `appmenu`, `menu`, `icon`, `spacer`, empty names and unknown names produce no button.
5. Each button MUST be kept only at its first position, scanning the leading side first and then the trailing side; later occurrences, on either side, MUST be dropped (`close,close,close:minimize` gives leading `close`, trailing `minimize`; `icon, close:spacer,close,menu` gives leading `close`, trailing empty).
6. An empty value or `:` MUST give an empty layout.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/window_button_layout.dart, `Oito2WindowButtonLayout.parseGnome`

## KDE button layout

KDE Plasma's window manager (KWin) stores the window buttons as two strings of letter codes, `ButtonsOnLeft` and `ButtonsOnRight`, such as `MS` and `HIAX`. This rule turns them into a window button layout.

Vectors: [conformance/window/button-layout-kde.json](../conformance/window/button-layout-kde.json)

**Input**

- `buttonsOnLeft`: the `ButtonsOnLeft` string.
- `buttonsOnRight`: the `ButtonsOnRight` string.

**Output**

A window button layout `{leading, trailing}`.

**Rules**

1. Each character of `buttonsOnLeft`, in order, gives `leading`; each character of `buttonsOnRight`, in order, gives `trailing`.
2. Characters MUST be mapped case-sensitively by the table below. Every other character MUST be ignored, including the KWin codes for other buttons (for example `M` menu, `S` on all desktops, `H` help, `F` keep above, `B` keep below), lower-case letters and whitespace.
3. Each button MUST be kept only at its first position, scanning `buttonsOnLeft` first and then `buttonsOnRight`; later occurrences MUST be dropped (`XX` and `XIA` give leading `close`, trailing `minimize`, `maximize`).
4. Empty strings give empty lists.

| Letter | Button |
|---|---|
| `I` | `minimize` |
| `A` | `maximize` |
| `X` | `close` |

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/window_button_layout.dart, `Oito2WindowButtonLayout.parseKde`

## Xfwm button layout

Xfce's window manager (xfwm4) stores the window buttons in a `button_layout` string of letter codes with a `|` title marker, such as `O|HMC`. This rule turns that string into a window button layout.

Vectors: [conformance/window/button-layout-xfwm.json](../conformance/window/button-layout-xfwm.json)

**Input**

- `value`: the `button_layout` string.

**Output**

A window button layout `{leading, trailing}`.

**Rules**

1. `value` MUST be split on every `|` into sides. The characters of the first side give `leading`; the characters of the second side, when present, give `trailing`. A third and any further sides MUST be ignored.
2. Without a `|`, the whole value is the leading side and `trailing` is empty (`HMC` gives leading `minimize`, `maximize`, `close`).
3. Characters MUST be mapped case-sensitively by the table below. Every other character MUST be ignored, including the xfwm4 codes for other buttons (for example `O` menu, `S` stick, `T` shade), lower-case letters and whitespace.
4. Each button MUST be kept only at its first position, scanning the leading side first and then the trailing side; later occurrences MUST be dropped (`C|C` gives leading `close`, trailing empty).
5. An empty value or `|` MUST give an empty layout.

| Letter | Button |
|---|---|
| `H` | `minimize` |
| `M` | `maximize` |
| `C` | `close` |

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/window_button_layout.dart, `Oito2WindowButtonLayout.parseXfwm`

## Default button layouts

When no layout can be read from the system, each window control style has a default layout.

Vectors: [conformance/window/button-layout-default.json](../conformance/window/button-layout-default.json)

**Input**

- `style`: a window control style, as in [Window control style](#window-control-style).

**Output**

A window button layout `{leading, trailing}`.

**Rules**

1. The default layout MUST follow the table below.

| `style` | `leading` | `trailing` |
|---|---|---|
| `macos` | `close`, `minimize`, `maximize` | empty |
| `none` | empty | empty |
| `gnome`, `breeze`, `xfwm`, `cosmic`, `windows` | empty | `minimize`, `maximize`, `close` |

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/window_button_layout.dart, `Oito2WindowButtonLayout.defaultFor`

## Window control style

Window control buttons are drawn in the visual family of the platform and, on Linux, of the desktop environment. This rule picks that family, or none where the app does not own a desktop window.

Vectors: [conformance/window/control-style.json](../conformance/window/control-style.json)

**Input**

- `os`, `isWeb`: as in [Platform flags](platform.md#platform-flags).
- `desktopEnvironment`: a desktop environment value as in [Desktop environment detection](platform.md#desktop-environment-detection), or `null`.

**Output**

One window control style: `gnome`, `breeze`, `xfwm`, `cosmic`, `windows`, `macos` or `none`.

**Rules**

1. When the app is not a native desktop app (`isDesktopNative` is false: on the web on any operating system, and on `android`, `ios` and `fuchsia`), the result MUST be `none`, whatever `desktopEnvironment` is.
2. On native `windows` the result MUST be `windows`, and on native `macos` it MUST be `macos`; `desktopEnvironment` is ignored on both.
3. On native `linux` the result MUST follow the table below. Every other desktop environment, including `unknown` and `null`, MUST give `gnome`.

| `desktopEnvironment` (native Linux) | Result |
|---|---|
| `kde` | `breeze` |
| `xfce` | `xfwm` |
| `cosmic` | `cosmic` |
| `gnome`, `budgie`, `cinnamon`, `mate`, `lxqt`, `pantheon`, `unity`, `unknown`, `null` | `gnome` |

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/window_button_layout.dart, `Oito2WindowControlStyle.resolve`

## Window decoration

A desktop window's title bar and borders are drawn either by the app (client-side decorations) or by the system (server-side decorations). The app chooses a decoration mode; in automatic mode the choice follows the platform and the Linux desktop, so the app matches the other apps of that desktop. The mode can be switched while the app runs. There are no conformance vectors for this section yet.

**Input**

- `mode`: the requested decoration mode, `auto`, `clientSide` or `serverSide`.
- `os`, `isWeb`: as in [Platform flags](platform.md#platform-flags).
- `desktopEnvironment`: on native Linux, the result of [Desktop environment detection](platform.md#desktop-environment-detection) on the process environment variables `XDG_CURRENT_DESKTOP` and `DESKTOP_SESSION`; it MAY be `null`.

**Output**

The resolved decoration, `clientSide` or `serverSide`.

**Rules**

1. When `mode` is `clientSide` or `serverSide`, the result MUST be `mode` itself, on every platform and desktop.
2. When `mode` is `auto` and the app is not native Linux (native `windows` or `macos`, the web, `android`, `ios`, `fuchsia`), the result MUST be `clientSide`.
3. When `mode` is `auto` on native Linux, the result MUST follow the table below. Every desktop not listed as client-side, including `unknown` (such as tiling window managers) and `null`, MUST give `serverSide`.

| `desktopEnvironment` (native Linux, `auto`) | Result |
|---|---|
| `gnome`, `cosmic`, `kde`, `budgie`, `pantheon` | `clientSide` |
| `cinnamon`, `xfce`, `mate`, `lxqt`, `unity`, `unknown`, `null` | `serverSide` |

4. The default requested mode MUST be `auto`.
5. With a resolved `clientSide` decoration, the system title bar MUST be hidden and the app draws its own title bar with the window buttons in the [window control style](#window-control-style) and the system button layout. The native window buttons MUST be hidden, except on macOS, where the native buttons stay visible over the hidden title bar and the app's title bar leaves room for them instead of drawing its own (no room is left in full-screen mode).
6. With a resolved `clientSide` decoration on Linux, the window has no native resize borders, so the app SHOULD place invisible resize areas along its borders (the reference uses a 6-pixel band on each side and 16-pixel corners, with resize cursors) that start a native resize when dragged. The resize areas MUST be absent while the window is maximized, in full-screen mode or server-side decorated. Windows and macOS keep their native resize borders.
7. With a resolved `serverSide` decoration, the system title bar, borders and window buttons MUST be shown, and the app's title bar becomes a plain toolbar below it: it MUST show no window buttons and MUST NOT move the window, maximize it or open the window menu.
8. The window state MUST expose whether the window is server-side decorated, initially the result of rules 1 to 3 for the requested mode.
9. Switching the mode while the app runs MUST record the new requested mode (`auto` included) and resolve it with rules 1 to 3. When the resolved decoration differs from the current one, the system title bar and window buttons MUST be shown or hidden accordingly and the server-side state updated; when it is the same, the window MUST NOT be changed (for example, switching from `auto` to `clientSide` on GNOME changes nothing on screen).
10. The desktop environment is detected when the mode is resolved; a change of desktop during the session is not followed.
11. Where the app does not own a desktop window (the web, `android`, `ios`), there is no window to decorate: the decoration mode has no effect and the title bar adapts on its own (no window buttons).

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/window/window_decoration.dart, `Oito2DecorationMode.resolve` (live switching: packages/oito2_ui_window/lib/src/native_window_controller.dart, `Oito2NativeWindowController.setDecorationMode`; initial setup: packages/oito2_ui_window/lib/src/window_io.dart, `ensureInitialized`)
