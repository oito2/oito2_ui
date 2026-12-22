# Shape

🌐 **Language:** English · [Português](../pt-br/shape.md)

Corners are generous by default, following the radius scale of the COSMIC desktop. The user picks one of three roundness levels; on COSMIC the level follows the system setting.

Values: [`radius` tokens](tokens.md#radius).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-shape-spacing-dark.svg">
  <img alt="Corner radius of each step at the three roundness levels, and spacing of each step at the three densities" src="../img/guide-shape-spacing-light.svg" width="100%">
</picture>

## Radius steps

| Step | Used by | Round (default) | Slightly round | Square |
|---|---|---|---|---|
| `xs` | Check boxes; menus and dropdown lists, with their items | 4 | 2 | 2 |
| `s` | Text fields (the search field too), navigation and sidebar items, chips, tooltips, islands | 8 | 8 | 2 |
| `m` | Cards, popovers, dialogs, sheets | 16 | 8 | 2 |
| `l` | Large app surfaces | 32 | 8 | 2 |
| `full` | Buttons, the command search button, badges | pill | 8 | 2 |

- Components pick a **step**, never a number: the level turns the step into a radius. A custom component MUST do the same, so it follows the user's choice.
- The default level is **round** everywhere except on COSMIC, where it follows the system.
- Nested shapes keep their own step: a list item with the `s` radius inside a card with the `m` radius.

