# Elevation and motion

🌐 **Language:** English · [Português](../pt-br/elevation-and-motion.md)

## Elevation

OITO2 UI is flat and tonal.

- **Fixed panels** (sidebar, content, context panel, bars) are separated by their surface tone and, where needed, a thin `outlineVariant` line. They cast no shadow.
- **Overlays** (menus, popovers, hover cards, dialogs, sheets, toasts) cast one short shadow, so they read as floating above the content; all but dialogs also have a thin outline.
- A higher surface container step means a higher layer: `surfaceContainerLow` under `surfaceContainer` under `surfaceContainerHigh`.
- Modal overlays dim what is behind them with the scheme's `scrim`.

## Motion

Motion is short and purposeful: it shows where something came from or went, and never delays the user.

Values: [`motion` tokens](tokens.md#motion).

| Duration | Token | Use |
|---|---|---|
| 100 ms | `motion.duration.fast` | Hover and press feedback, small state changes |
| 160 ms | `motion.duration.normal` | The default: markers sliding, sections opening, fades |
| 240 ms | `motion.duration.slow` | Panels, sheets and drawers entering and leaving |
| 360 ms | `motion.duration.emphasis` | Rare emphasis on a large change of the screen |

- A tooltip appears after the pointer rests on its control for 500 ms (`motion.delay.tooltip`), and a hover card after the same time (`motion.delay.hoverCardOpen`); the hover card closes 300 ms after the pointer leaves (`motion.delay.hoverCardClose`), so the pointer can reach it.
- A toast closes after 4 s (`motion.delay.toast`), a copy button shows its confirmation for 1.5 s (`motion.delay.copied`), and a pause of 600 ms (`motion.delay.typeAhead`) starts a new search when the user types in a list. A finger that rests on an element for 500 ms (`motion.delay.longPress`) makes a long press. These waits do not change with reduced motion.
- Use the standard easing, `motion.easing.standard` (`cubic-bezier(0.2, 0, 0, 1)`): fast at the start, gentle at the end.
- **Reduced motion:** when the system or the app asks for reduced motion, every component MUST change state at once, with no animation. Custom animations MUST follow the same setting.
- Page transitions follow the platform: on Linux and Windows the new page fades in while sliding a short distance; other platforms keep their native transition.
- Nothing moves on its own except to report progress (spinners, progress bars) or content the user started (a marquee for text that does not fit, a carousel the user scrolls).
