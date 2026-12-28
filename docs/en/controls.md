# Choosing controls

🌐 **Language:** English · [Português](../pt-br/controls.md)

The right control makes a choice obvious before the user touches it. These rules say which control to use for which choice, how to label it and when to hide or disable it. The controls themselves are in the [component catalog](components.md).

## Choices

| The choice | Control |
|---|---|
| One feature, on or off, taking effect at once | **Switch** |
| One option to agree to or include, applied with a form | **Checkbox** |
| Several independent options from a list | **Checkboxes** |
| One option from two to five, all worth seeing | **Radio buttons**, or a **segment group** when the options fit in one or two words or an icon each |
| One option from a long list | **Select** (dropdown list); with search when the list is longer than about fifteen items |
| A view or mode of the same content, such as list or grid | **Segment group** |
| A number in a range | **Slider** when the exact value matters little, a **number entry** when it does |
| A command | **Button**; a **menu button** when there are several related commands |

- A **menu button** is a standard button, or an icon button with a tooltip, that opens a menu of commands. When one of the commands is the main one, use a **split button** instead: the main action on the button, the others in its menu. A **popup menu button** looks like a field and picks a value, not a command.
- A switch never sits inside a list item that opens something else, and never needs a Save button: it acts at once.
- In a segment group, use only icons or only text across its options, not a mix; icon-only options have tooltips.
- Clicking or tapping the label of a checkbox, radio button or switch toggles it.

## Labels

- A **switch** names the feature, not the action or the state: "Notifications", "Automatic updates"; not "Enable notifications" or "On".
- A **checkbox** label is a short phrase that reads true when it is checked: "Remember this device".
- A **button** names the action with a verb, or the place it goes: "Save", "Add account", "Import 20 photos". Never a state ("Low battery") or "OK".
- An **icon-only button** always has a tooltip that names its action and shows its shortcut, if any: "Search (Ctrl+F)".
- A **search field** says what it searches: "Search contacts"; for an online service, the service's name.
- A **back button** names where it goes when that helps more than an arrow alone: "All settings".

## Disabled or hidden

- **Disable** a control whose action is not possible yet, but will be: Forward with no history, Delete with nothing selected. The user sees it, and assistive technologies still announce it.
- **Hide** a control that doesn't apply here at all: settings for a second screen when there is one screen, a clear button in an empty search field. When it appears or disappears while the user looks, it does so with a short transition.
- A disabled control SHOULD say why in its tooltip when the reason isn't obvious ("Select a file to delete").
- Never show a control that does nothing when used.

## Menus, popovers and dialogs

- A **menu** lists commands or options, each a verb or a place; it closes when one is picked.
- A **popover** holds a few quick controls about the thing it points to, such as the zoom of a document; it closes when the user clicks outside. Not for a plain list of commands (use a menu) and not for a task that takes more than a few seconds (use a dialog, a sheet or a page).
- A menu item that needs more input before it acts ends with an ellipsis: "Rename…", "Export…". See [Content](content.md#typographic-characters).

## Preferences

- Put a setting next to what it affects when the user changes it often, such as sort order above a list; collect the rest in the app's settings page.
- Settings apply at once and need no Save button ([Saving](user-workflow.md#saving)).
- A settings page with several groups uses a [master-detail](../../spec/layout.md#master-detail) page, or tabs when there are two to five groups.
