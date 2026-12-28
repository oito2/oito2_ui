# Platform and system settings

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY in this document are to be interpreted as described in RFC 2119.

## Desktop environment detection

An app on a Linux desktop adapts its window controls and reads its system settings from the stores of the desktop environment it runs in. This rule names that desktop from the two environment variables that session managers set: `XDG_CURRENT_DESKTOP` and `DESKTOP_SESSION`.

Vectors: [conformance/platform/desktop-environment.json](../conformance/platform/desktop-environment.json)

**Input**

- `xdgCurrentDesktop`: the value of `XDG_CURRENT_DESKTOP`, a string, or `null` when the variable is not set.
- `desktopSession`: the value of `DESKTOP_SESSION`, a string, or `null` when the variable is not set.

**Output**

One desktop environment value: `gnome`, `kde`, `xfce`, `budgie`, `cosmic`, `cinnamon`, `mate`, `lxqt`, `pantheon`, `unity` or `unknown`.

**Rules**

1. A `null` input MUST be treated as the empty string.
2. A single name is recognized as follows: remove leading and trailing whitespace, convert it to lower case, then look it up in the table below. A name that is not in the table, including the empty name, is not recognized.
3. `xdgCurrentDesktop` MUST be split on every colon (`:`) into entries, kept in their original order. Empty entries are kept and are simply not recognized. No other character separates entries.
4. The entries of `xdgCurrentDesktop` MUST be checked in order; the result is the desktop of the first recognized entry. Later entries MUST NOT be considered once one is recognized (for example `Budgie:GNOME` gives `budgie`, `Pop:GNOME` gives `gnome` because `pop` is not recognized).
5. Only when no entry of `xdgCurrentDesktop` is recognized, `desktopSession` MUST be recognized as one whole name (it is not split on colons); the result is its desktop.
6. When neither step gives a desktop, the result MUST be `unknown`. This covers unset and empty variables and desktops or window managers not listed below (for example `Hyprland` or `sway`).

| Recognized name (lower case, trimmed) | Result |
|---|---|
| `gnome`, `gnome-classic`, `gnome-xorg`, `gnome-wayland` | `gnome` |
| `kde`, `plasma`, `plasmawayland`, `plasmax11` | `kde` |
| `xfce`, `xfce4`, `xubuntu` | `xfce` |
| `budgie`, `budgie-desktop` | `budgie` |
| `cosmic` | `cosmic` |
| `x-cinnamon`, `cinnamon`, `cinnamon2d` | `cinnamon` |
| `mate` | `mate` |
| `lxqt`, `lubuntu` | `lxqt` |
| `pantheon` | `pantheon` |
| `unity`, `unity7` | `unity` |

The same table applies to both variables.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/desktop_environment.dart, `Oito2DesktopEnvironment.detect`

## Platform flags

Components choose their ergonomics (window chrome, touch targets, density) from a small set of boolean flags derived from the operating system and from whether the app runs inside a web browser.

Vectors: [conformance/platform/platform-flags.json](../conformance/platform/platform-flags.json)

**Input**

- `os`: the operating system, one of `android`, `fuchsia`, `ios`, `linux`, `macos`, `windows`. On the web it is the operating system of the browser host.
- `isWeb`: `true` when the app runs inside a web browser.

**Output**

An object with the boolean fields `isDesktopNative`, `isTouch`, `isWebTouch`, `usesTouchInput`, `isLinux`, `isWindows`, `isMacOS`, `isAndroid`, `isIOS`.

**Rules**

1. A desktop operating system is `linux`, `windows` or `macos`. `android`, `ios` and `fuchsia` are touch-first operating systems.
2. `isDesktopNative` MUST be true exactly when `isWeb` is false and `os` is a desktop operating system.
3. `isTouch` MUST be true exactly when `isWeb` is false and `os` is a touch-first operating system.
4. `isWebTouch` MUST be true exactly when `isWeb` is true and `os` is a touch-first operating system.
5. `usesTouchInput` MUST be `isTouch || isWebTouch`.
6. `isLinux`, `isWindows`, `isMacOS`, `isAndroid` and `isIOS` MUST be true exactly when `os` is `linux`, `windows`, `macos`, `android` or `ios` respectively. They MUST NOT depend on `isWeb`: `os: linux, isWeb: true` gives `isLinux: true`.
7. There is no flag for `fuchsia`; on `fuchsia` all five operating system flags are false.
8. On the web with a desktop operating system, `isDesktopNative`, `isTouch`, `isWebTouch` and `usesTouchInput` are all false.

| `os` | `isWeb` | `isDesktopNative` | `isTouch` | `isWebTouch` | `usesTouchInput` |
|---|---|---|---|---|---|
| `linux`, `windows`, `macos` | false | true | false | false | false |
| `linux`, `windows`, `macos` | true | false | false | false | false |
| `android`, `ios`, `fuchsia` | false | false | true | false | true |
| `android`, `ios`, `fuchsia` | true | false | false | true | true |

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/platform_info.dart, `Oito2Platform`

## Fallback system settings

An app needs a complete set of system settings before the real ones have been read, and on platforms where they cannot be read. The fallback derives every setting from the platform alone and an optional desktop environment.

Vectors: [conformance/platform/system-settings-fallback.json](../conformance/platform/system-settings-fallback.json)

**Input**

- `os`, `isWeb`: as in [Platform flags](#platform-flags).
- `desktopEnvironment`: a desktop environment value as in [Desktop environment detection](#desktop-environment-detection), or `null`.

**Output**

An object with the fields:

- `desktopEnvironment`: a desktop environment value or `null`.
- `windowControlStyle`: a window control style value (see the window specification).
- `windowButtonLayout`: an object `{leading, trailing}`, each a list of `minimize`, `maximize`, `close`.
- `accentColor`: a color or `null`.
- `colorScheme`: `light`, `dark` or `null`.
- `highContrast`: a boolean.
- `reduceMotion`: a boolean or `null`.
- `textScaleFactor`: a number or `null`.
- `cursorSize`: an integer or `null`.
- `roundness`: `round`, `slightlyRound`, `square` or `null`.
- `density`: `compact`, `standard`, `spacious` or `null`.

**Rules**

1. When `os` is `linux` and `isWeb` is false (native Linux), `desktopEnvironment` MUST be the input `desktopEnvironment`, or `unknown` when the input is `null`.
2. On every other platform, `desktopEnvironment` MUST be `null`, whatever the input (the input is ignored).
3. `windowControlStyle` MUST be the result of [Window control style](window.md#window-control-style) for `os`, `isWeb` and the `desktopEnvironment` of the output (not of the input).
4. `windowButtonLayout` MUST be the [default button layout](window.md#default-button-layouts) of that `windowControlStyle`.
5. `accentColor` and `colorScheme` MUST be `null`, and `highContrast` MUST be false.
6. `reduceMotion`, `textScaleFactor`, `cursorSize`, `roundness` and `density` MUST be `null` (unknown).

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/system_settings.dart, `Oito2SystemSettings.fallback`

## System settings sources

This section describes how the settings reader composes the real system settings, field by field, from the stores of each platform and Linux desktop, and how it reads them again when they change. The output has the same fields as [Fallback system settings](#fallback-system-settings). The vectors cover rules 1 to 25 with the contents of the stores given; what depends on live stores (rules 3 and 4 on time limits and paths, and rules 26 to 30) is checked by the tests of each implementation.

Vectors: [conformance/platform/system-settings.json](../conformance/platform/system-settings.json)

**Input**

- The platform (`os`, `isWeb`).
- The process environment variables (`XDG_CURRENT_DESKTOP`, `DESKTOP_SESSION`, `XDG_SESSION_TYPE`, `XDG_CONFIG_HOME`, `HOME`).
- On native Linux: the XDG desktop portal settings interface (`org.freedesktop.portal.Settings`, namespace `org.freedesktop.appearance`), the GSettings store (dconf), and the user's configuration files.
- The toolkit or operating system accent color, and the platform accessibility and display preferences (high contrast, light or dark, reduced motion, text scale).

In the vectors, a member that is left out was not found or not reported:

- `os`, `isWeb`: the platform.
- `environment`: the environment variables, by name.
- `gsettings`: the GSettings values, by `schema/key`. A number with a decimal point is a floating-point value (type `d`), and one without it an integer.
- `files`: the contents of the configuration files, by path relative to the configuration directory.
- `portal`: the portal values, without their variants, by key: `accent-color` (a list of numbers), `color-scheme` and `reduced-motion` (unsigned integers).
- `platform`: what the toolkit or the operating system reports: `accentColor`, `highContrast`, `colorScheme`, `reduceMotion` (whether it reports disabled animations or reduced motion) and `textScaleFactor`.

An implementation that takes values already read from the files runs the cases through its file readers first.

**Output**

A system settings object with the fields of [Fallback system settings](#fallback-system-settings).

**Rules**

General

1. The reader MUST compute the platform flags and the fallback settings for the platform and the detected desktop. `desktopEnvironment` MUST be the result of [Desktop environment detection](#desktop-environment-detection) on `XDG_CURRENT_DESKTOP` and `DESKTOP_SESSION` on native Linux, and `null` elsewhere. `windowControlStyle` MUST always be the fallback's style; it is never read from a store.
2. A store that fails to read, or reads a value of the wrong type, MUST count as missing; one broken store MUST NOT prevent reading the others.
3. On native Linux, each portal setting that does not answer within 1 second MUST count as missing. A portal value MAY be wrapped in one or more variants; the reader MUST unwrap them. The portal setting is read with `ReadOne`, or with `Read` when the portal does not know `ReadOne`; a reader MAY instead read the whole namespace with one `ReadAll` call, under the same limit.
4. Configuration file paths below are relative to `$XDG_CONFIG_HOME`, or to `$HOME/.config` when `XDG_CONFIG_HOME` is unset or empty. A relative `XDG_CONFIG_HOME` SHOULD count as unset, as the XDG Base Directory Specification asks. When neither variable is set, every file reads as missing. A file larger than 1 MiB, or that is not a regular file, SHOULD read as missing. A path that leaves that directory MUST read as missing. Within one read, each file SHOULD be read once, however many settings use it. On native Linux the settings MAY be read concurrently.
5. INI files (`kwinrc`, `kdeglobals`, `kcmfonts`, `kcminputrc`, `lxqt/session.conf`) are parsed line by line: each line is trimmed; empty lines and lines starting with `#` or `;` are skipped; a line `[name]` starts the group `name` (the whole text between the outer brackets, so `[a][b]` is the group `a][b`); in other lines the key is the trimmed text before the first `=` (a line whose `=` is missing or first is skipped) and the value is the trimmed text after it. The first matching key of the requested group wins. Key and group names match exactly; a key with a suffix such as `Key[$e]` does not match `Key`. Lines before the first group header belong to no group.
6. Xfconf channel files (`xfwm4.xml`, `xsettings.xml`) are searched for the first `<property name="NAME" ... value="...">` element whose `name` attribute is the requested name, written before its `value` attribute, anywhere in the file (nesting is ignored, so `DPI` finds the `DPI` property inside `Xft`). The entities `&lt;`, `&gt;`, `&quot;`, `&apos;` and `&amp;` in the value are decoded.
7. COSMIC stores each setting in its own file under `cosmic/`. A boolean file is `true` or `false` after trimming; any other content is not a boolean. An optional integer file is `Some(n)` (spaces allowed inside the parentheses) or a bare integer `n`; `None` or any other content is no integer.

Platforms other than native Linux

8. `windowButtonLayout` MUST be the fallback's layout. `accentColor` MUST come from the toolkit or operating system accent (on Windows, macOS and Android the system accent). `highContrast` MUST be the platform's accessibility preference. `colorScheme` MUST be the platform's light or dark preference. `reduceMotion` MUST be true when the platform reports disabled animations or reduced motion; otherwise false on platforms that report the preference (touch platforms and the web) and `null` on native Windows and macOS. `textScaleFactor` MUST be the platform's text scale factor, or `null` when the platform has no such setting (macOS) and the toolkit reports none. `cursorSize`, `roundness` and `density` MUST be `null`.

Native Linux: window button layout

9. The layout is read per desktop. When the value is missing or not a string, the fallback's layout MUST be used.

| Desktop | Source | Parsed by |
|---|---|---|
| `cinnamon` | GSettings `org.cinnamon.desktop.wm.preferences` `button-layout` | [GNOME button layout](window.md#gnome-button-layout) |
| `mate` | GSettings `org.mate.Marco.general` `button-layout` | [GNOME button layout](window.md#gnome-button-layout) |
| `kde` | `kwinrc`, group `org.kde.kdecoration2`, keys `ButtonsOnLeft` and `ButtonsOnRight` | [KDE button layout](window.md#kde-button-layout) |
| `xfce` | `xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml`, property `button_layout` | [Xfwm button layout](window.md#xfwm-button-layout) |
| `cosmic` | `cosmic/com.system76.CosmicTk/v1/show_minimize` and `cosmic/com.system76.CosmicTk/v1/show_maximize` | rule 10 |
| every other desktop (`gnome`, `budgie`, `pantheon`, `unity`, `lxqt`, `unknown`) | GSettings `org.gnome.desktop.wm.preferences` `button-layout` | [GNOME button layout](window.md#gnome-button-layout) |

10. On `kde`, a missing `ButtonsOnLeft` MUST read as `MS` and a missing `ButtonsOnRight` as `HIAX` (a missing `kwinrc` gives both defaults). On `xfce`, a missing `button_layout` MUST read as `O|SHMC`. On `cosmic`, the layout MUST be leading empty and trailing `minimize` (when shown), `maximize` (when shown), `close`, in that order; each flag file that is missing or not a boolean MUST count as `true` (shown).

Native Linux: accent color

11. The portal `accent-color` comes first: a structure of exactly three doubles (red, green, blue), each between 0 and 1 inclusive, gives an opaque color; any other shape or a channel outside 0 to 1 means no portal accent.
12. Without a portal accent, on `kde` the `AccentColor` key of group `General` in `kdeglobals` MUST be read as `r,g,b`: exactly three comma-separated integers (each trimmed) from 0 to 255, giving an opaque color; anything else gives no color.
13. Without a portal accent, on `gnome` only (not on the other desktops that may install the schema), GSettings `org.gnome.desktop.interface` `accent-color` MUST be mapped by name: `blue` `#3584E4`, `teal` `#2190A4`, `green` `#3A944A`, `yellow` `#C88800`, `orange` `#ED5B00`, `red` `#E62D42`, `pink` `#D56199`, `purple` `#9141AC`, `slate` `#6F8396`. Any other value gives no color.
14. When the previous steps give no color, the toolkit theme accent MUST be used (on Linux the GTK theme's selection color); a fully transparent color counts as no accent, giving `null`.

Native Linux: high contrast

15. `highContrast` MUST be true when the platform accessibility preference asks for it or the desktop asks for it. On `kde` the desktop asks when the `ColorScheme` key of group `General` in `kdeglobals`, in lower case, contains `contrast`. On every other desktop it asks when GSettings `org.gnome.desktop.a11y.interface` `high-contrast` is `true`, or when `org.gnome.desktop.interface` `gtk-theme`, in lower case, contains `highcontrast`.

Native Linux: color scheme

16. The portal `color-scheme` comes first: the unsigned integer 1 gives `dark`, 2 gives `light`; any other value is no preference.
17. With no portal preference, the desktop store decides:

| Desktop | Source | Result |
|---|---|---|
| `kde` | `kdeglobals`: `ColorScheme` in group `General`, or when missing `LookAndFeelPackage` in group `KDE` | `dark` when the value in lower case contains `dark`; otherwise `null` (never `light`) |
| `cosmic` | `cosmic/com.system76.CosmicTheme.Mode/v1/is_dark` | `true` gives `dark`, `false` gives `light`, otherwise `null` |
| `xfce`, `lxqt` | none | `null` |
| every other desktop | GSettings `org.gnome.desktop.interface` `color-scheme` | `prefer-dark` gives `dark`, `prefer-light` gives `light`, otherwise `null` |

Native Linux: reduced motion

18. The reader MUST collect answers, each true, false or unknown: the platform preference (true when it reports disabled animations or reduced motion, unknown otherwise), the portal `reduced-motion` (unsigned integer 1 is true, any other unsigned integer is false, anything else or missing is unknown), and the desktop answers of the table below. An animation switch answers the negation of its boolean value, and unknown when it is not a boolean.
19. `reduceMotion` MUST be true when any answer is true; otherwise false when any answer is false; otherwise `null`.

| Desktop | Desktop answers |
|---|---|
| `kde` | `AnimationDurationFactor` in group `KDE` of `kdeglobals`, parsed as a number: true when it equals 0, false otherwise (including missing or unparsable) |
| `cinnamon` | switch `org.cinnamon.desktop.interface` `enable-animations`; switch `org.cinnamon` `desktop-effects-workspace` |
| `mate` | switch `org.mate.interface` `enable-animations`; switch `org.mate.interface` `gtk-enable-animations` |
| `xfce`, `lxqt`, `cosmic` | none |
| every other desktop | switch `org.gnome.desktop.interface` `enable-animations`; `org.gnome.desktop.a11y.interface` `reduced-motion`: `reduce` is true, `no-preference` is false, anything else unknown |

Native Linux: text scale factor

20. A font DPI converts to a factor by dividing it by 96; a DPI of 0 or less (the automatic DPI) gives `null`.

| Desktop | Source | Result |
|---|---|---|
| `kde` | when `XDG_SESSION_TYPE` is exactly `wayland`: none; otherwise `forceFontDPI` in group `General` of `kcmfonts`, parsed as an integer | `1.0` on Wayland; the DPI factor when the DPI is a positive integer; otherwise `1.0` |
| `xfce` | `xfce4/xfconf/xfce-perchannel-xml/xsettings.xml`, property `DPI`, parsed as an integer | `1.0` when the file or the property is missing; the DPI factor when positive; `null` otherwise (unparsable or automatic) |
| `mate` | GSettings `org.mate.font-rendering` `dpi` | the DPI factor when it is a positive number, otherwise `null` |
| `cinnamon` | GSettings `org.cinnamon.desktop.interface` `text-scaling-factor` | the value when it is a positive floating-point number, otherwise `null` |
| `cosmic`, `lxqt` | none | `null` |
| every other desktop | GSettings `org.gnome.desktop.interface` `text-scaling-factor` | the value when it is a positive floating-point number, otherwise `null` |

21. The factor is the system preference as read. Text MUST be scaled by it once: where the toolkit already applies the desktop's text scale (in the reference implementation, the toolkit reads `org.gnome.desktop.interface text-scaling-factor`, which covers `gnome`, `budgie`, `pantheon`, `unity` and `unknown`), the factor MUST NOT be applied again; on the other Linux desktops a known factor replaces the toolkit's system text scale instead of multiplying it, unless the app overrides the text scale itself.

Native Linux: cursor size

22. Only a positive integer is a size; 0 or less (the cursor theme's default), a missing value or an unparsable value gives `null`.

| Desktop | Source |
|---|---|
| `kde` | `cursorSize` in group `Mouse` of `kcminputrc`; a missing key reads as 24 |
| `xfce` | `xsettings.xml`, property `CursorThemeSize` |
| `cosmic` | `cosmic/com.system76.CosmicComp/v1/cursor_size`, an optional integer |
| `lxqt` | `cursor_size` in group `Mouse` of `lxqt/session.conf` |
| `cinnamon` | GSettings `org.cinnamon.desktop.interface` `cursor-size` |
| `mate` | GSettings `org.mate.peripherals-mouse` `cursor-size` |
| every other desktop | GSettings `org.gnome.desktop.interface` `cursor-size` |

Native Linux: roundness and density

23. `roundness` and `density` MUST be `null` on every desktop but `cosmic`.
24. On `cosmic`, the active theme is the dark one unless `cosmic/com.system76.CosmicTheme.Mode/v1/is_dark` is `false` (a missing or non-boolean file selects dark). `roundness` comes from `cosmic/com.system76.CosmicTheme.Dark/v2/corner_radii` (or `.../Light/v2/corner_radii` for the light theme), or, when that file is missing, from the same key under `v1`. The first `radius_m`, followed by optional spaces, `:`, optional spaces, `(` or `[`, optional spaces and a number, gives the value: less than 0.5 away from 16 is `round`, less than 0.5 away from 8 is `slightlyRound`, any other number is `square`. Without such a number, or without the file, `roundness` is `null`.
25. On `cosmic`, `density` comes from `cosmic/com.system76.CosmicTk/v1/interface_density`, trimmed: `Compact` gives `compact`, `Standard` gives `standard`, `Spacious` gives `spacious`; anything else, or a missing file, gives `null`.

Reading again on changes

26. A watching reader MUST emit the current settings first, then read all settings again after each change notification. Notifications SHOULD be debounced (the reference waits 150 ms after the last one), so a burst produces one read. A new settings object MUST be emitted only when it differs from the last one emitted. A read overtaken by a newer one MUST be dropped. A failed read is reported as an error, and the last settings stay in use.
27. The change notifications are: the toolkit accent (where the platform reports its changes: Windows and macOS); on native Linux also the portal `SettingChanged` signal for `accent-color`, `color-scheme` and `reduced-motion`, and the desktop stores below. A GSettings schema notifies when any of its keys changes; a schema that is not installed never notifies.

| Desktop | Watched stores |
|---|---|
| `kde` | files `kwinrc`, `kdeglobals`, `kcmfonts`, `kcminputrc` |
| `xfce` | files `xfwm4.xml`, `xsettings.xml`; schemas `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |
| `cosmic` | files `show_minimize`, `show_maximize`, `is_dark`, `cursor_size`, `Dark/v2/corner_radii`, `Light/v2/corner_radii`, `Dark/v1/corner_radii`, `Light/v1/corner_radii`, `interface_density`; schemas `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |
| `cinnamon` | schemas `org.cinnamon.desktop.wm.preferences`, `org.cinnamon.desktop.interface`, `org.cinnamon`, `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |
| `mate` | schemas `org.mate.Marco.general`, `org.mate.interface`, `org.mate.font-rendering`, `org.mate.peripherals-mouse`, `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |
| `lxqt` | schema `org.gnome.desktop.wm.preferences`; file `lxqt/session.conf`; schemas `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |
| every other desktop | schemas `org.gnome.desktop.wm.preferences`, `org.gnome.desktop.interface`, `org.gnome.desktop.a11y.interface` |

28. A watched file SHOULD notify both when it is written in place and when another file is renamed onto it. When its folder does not exist yet, the nearest existing ancestor SHOULD be watched until the folder appears, which notifies once. When the file is a symbolic link, the folder of its target SHOULD be watched too, following the link again whenever it changes.
29. The app SHOULD also read all settings again when the platform reports a change of its accessibility preferences, its light or dark preference or its text scale.
30. When `reduceMotion` is true, the app MUST disable animations; it MUST NOT re-enable animations that the platform already disables when `reduceMotion` is false or `null`.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_settings/lib/src/settings_reader.dart, `Oito2SystemSettingsReader` (with `config_parsers.dart` `Oito2ConfigParsers`, `io_sources.dart` and `oito2_settings.dart` `Oito2SystemSettingsScope`)
