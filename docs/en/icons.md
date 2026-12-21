# Icons

🌐 **Language:** English · [Português](../pt-br/icons.md)

## Interface icons

OITO2 UI uses the [Lucide](https://lucide.dev) icon set: outlined icons with rounded strokes that match Inter and the generous radii.

| Place | Pointer | Touch |
|---|---|---|
| Inside controls (buttons, fields, menus) | 16 px (`size.iconSize`) | 20 px (`size.iconSizeLarge`) |
| Navigation (rails, sidebars) | 20 px (`size.iconSizeLarge`) | 24 px (`size.iconSizeTouch`) |

- Icons take the color of the text next to them; an icon alone takes `onSurfaceVariant`, or the accent's text tone when it marks the selected item.
- An icon-only button MUST have a tooltip and an accessible label with the same words.
- Use one icon for one meaning across the app. Don't use an icon only as decoration next to every item of a list.
- Status icons (success, warning, error, info) always come with their status color and a word, never alone.

## File icons

Files show icons from the freedesktop Icon Naming Specification, picked from the MIME type, so a file list shows the same icon in every SDK and on Linux the user's icon theme can draw it. The mapping is specified in [MIME type icons](../../spec/files.md#mime-type-icons).

## App and brand icons

App icons and the OITO2 brand marks are not interface icons; they belong to the brand assets.
