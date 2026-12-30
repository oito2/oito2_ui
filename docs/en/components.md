# Components

🌐 **Language:** English · [Português](../pt-br/components.md)

The components of OITO2 UI, by family, with their status in each SDK. A component follows the [foundations](README.md#contents) and the [accessibility](accessibility.md) rules in every SDK; where its behavior can be measured, the **Rules** column links to its specification and conformance vectors.

Standard controls that every toolkit has (buttons, text fields, dialogs, menus, chips, tooltips) are not listed: the SDKs style the toolkit's own controls with the OITO2 theme, so they follow the same foundations.

Status:

| Mark | Meaning |
|---|---|
| ✓ | Available in the SDK; the package is named when it is not the main one. The SDK's changelog gives the version that added it |
| — | Planned: the SDK implements it on its way to OITO2 UI 1.0 |

OITO2 UI SDKs for Iced and Svelte will be built on this product; their components arrive in their later releases.


## Actions

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Icon button | A square button with only an icon, at the control height |  | ✓ | — | — |
| Option button | A small outlined button for secondary options, such as the buttons next to a list |  | ✓ | — | — |
| Split button | A main action with an attached menu of related actions |  | ✓ | — | — |
| Busy button | Shows a busy state on any button without changing its size |  | ✓ | — | — |
| Copy button | Copies a text to the clipboard |  | ✓ | — | — |
| Toggle group | A joined row of buttons that turn on and off, such as text formatting |  | ✓ | — | — |
| Command palette | Searches and runs the app's commands, with their shortcuts | [Shortcut dispatch](../../spec/shortcuts.md#shortcut-dispatch), [Command search](../../spec/search.md#command-search), [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Shortcuts help | Lists and searches the app's keyboard shortcuts, by group | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Command search button | The search field look-alike that opens the command palette | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Shortcut label | Shows a shortcut as key caps, in the platform's notation | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels) | ✓ | — | — |
| Shortcut recorder | A field that records a one-chord shortcut, as in keyboard settings |  | ✓ | — | — |
| Download trigger | Saves a file built on demand |  | ✓ `oito2_ui_files` | — | — |

## Selection and input

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Checkbox, check button | A check box, alone or with a clickable label |  | ✓ | — | — |
| Radio, radio button | A radio button, alone or with a clickable label |  | ✓ | — | — |
| Switch, switch button | A switch, alone or with a clickable label |  | ✓ | — | — |
| Toggle button | A compact row with a toggle control, a title and a subtitle |  | ✓ | — | — |
| Segment group | Mutually exclusive choices with a sliding marker |  | ✓ | — | — |
| Choice chip bar | Filters picked from connected pill segments | [Sideways scrolling](../../spec/layout.md#sideways-scrolling), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Slider, angle slider | A value on a track; an angle on a dial |  | ✓ | — | — |
| Range slider | A range between two values on a track, with optional marks |  | ✓ | — | — |
| Rating | A row of stars |  | ✓ | — | — |
| Color disk, color picker | A selectable swatch; a full color picker | [Writing a color](../../spec/color.md#writing-a-color), [Reading a color](../../spec/color.md#reading-a-color) | ✓ | — | — |
| Calendar | A month grid that picks a date or a range | [Date formats](../../spec/dates.md#date-formats), [Week numbers](../../spec/dates.md#week-numbers) | ✓ | — | — |
| Date picker | A field-like button that shows a date or a range and opens a calendar | [Date formats](../../spec/dates.md#date-formats) | ✓ | — | — |
| Date and time entry | A date and a time field that give one value | [Reading a date](../../spec/dates.md#reading-a-date), [reading a time](../../spec/dates.md#reading-a-time) | ✓ | — | — |
| Number entry | A number field with decrease and increase buttons | [Numbers in a field](../../spec/format.md#numbers-in-a-field), [Reading a number](../../spec/format.md#reading-a-number) | ✓ | — | — |
| PIN entry | A code in one-character cells |  | ✓ | — | — |
| Segmented entry | Short fields joined by a delimiter, such as an IP address |  | ✓ | — | — |
| Password field | Shows or hides the text and warns about Caps Lock; with the [password strength](../../spec/password.md) estimate | [Password strength](../../spec/password.md#password-strength) | ✓ | — | — |
| Search field | A field with a search icon and a clear button |  | ✓ | — | — |
| Copy field | A read-only field, such as a link or a token, with a copy button |  | ✓ | — | — |
| Tags field | Tags as chips with a text input after them |  | ✓ | — | — |
| Autocomplete | A field that suggests items as the user types |  | ✓ | — | — |
| Popup menu button | A field-like button that opens a menu of choices |  | ✓ | — | — |
| Select | A popup menu button that picks one value of a collection, with groups | [Grouped items](../../spec/collections.md#grouped-items) | ✓ | — | — |
| Editable label | A label that turns into a field to rename it in place |  | ✓ | — | — |
| Form | Groups fields, validates them and reports the errors | [Validation](../../spec/forms.md#validation) | ✓ | — | — |
| Form error summary | The errors left in a form, each with a link to its field | [Error summary](../../spec/forms.md#error-summary) | ✓ | — | — |
| Field label | The label of a field, above it and outside its border |  | ✓ | — | — |
| Unsaved changes guard | Asks before leaving a page with unsaved changes; its scope tracks them for the page switchers | [Unsaved changes](user-workflow.md#unsaved-changes), [Leaving with unsaved changes](../../spec/forms.md#leaving-with-unsaved-changes) | ✓ | — | — |
| File upload | A drop zone and the list of accepted and refused files | [Accepted types](../../spec/files.md#accepted-types), [Byte sizes](../../spec/format.md#byte-sizes) | ✓ `oito2_ui_files` | — | — |
| Signature pad | An area to sign with a pointer, finger or pen |  | ✓ `oito2_ui_extras` | — | — |
| Image cropper | Zooms, pans, rotates and crops an image |  | ✓ `oito2_ui_extras` | — | — |

## Navigation

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Navigation page | Top-level navigation that adapts to the width and the input | [Navigation style](../../spec/layout.md#navigation-style) | ✓ | — | — |
| Back button | The icon button that goes back to the previous page |  | ✓ | — | — |
| Navigation rail | A vertical bar of destinations: compact, labelled or extended | [Navigation style](../../spec/layout.md#navigation-style) | ✓ | — | — |
| Sidebar | The sidebar of the frame and islands layout, with sections | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Sidebar toggle button | Hides and shows the sidebar, at the start of the frame bar |  | ✓ | — | — |
| Account switcher | The current account with a menu to switch to another | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Menu bar | The classic text menu of an app | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Context menu | A menu on a secondary click, long press, Shift+F10 or the menu key |  | ✓ | — | — |
| Tab bar, vertical tabs | Tabs with a rounded marker; tabs beside their content | [Sideways scrolling](../../spec/layout.md#sideways-scrolling), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Breadcrumb | A path from the root to the current location | [Breadcrumb collapse](../../spec/widgets.md#breadcrumb-collapse) | ✓ | — | — |
| Pagination | Previous, next and page number buttons | [Pagination items](../../spec/widgets.md#pagination-items), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Page indicator | Dots for the current page of a carousel | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Steps | A step indicator with the current step's content | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Table of contents | The sections of a page, following the scroll |  | ✓ | — | — |
| Navigation menu | A website-style header menu with flyout panels |  | ✓ `oito2_ui_extras` | — | — |

## Layout and containers

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Island | A card of content over the frame |  | ✓ | — | — |
| Section | A titled group of content in a bordered container |  | ✓ | — | — |
| Page header | The title of a page inside an island, with a subtitle and actions |  | ✓ | — | — |
| Preferences group, preferences row | A titled list of settings rows, each with its control at the end | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Border container | A container with a thin border |  | ✓ | — | — |
| Selectable container | A container that can be selected, as in a grid of choices |  | ✓ | — | — |
| Expandable, expansion panel | A header that shows or hides content; a bordered accordion |  | ✓ | — | — |
| Tile, list tile | A row with leading and trailing widgets, for lists and settings |  | ✓ | — | — |
| Property list | Labels and values in two aligned columns | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Paned view, splitter | A pane and a page; panes with draggable dividers | [Pane size](../../spec/layout.md#pane-size), [Dragging a divider](../../spec/layout.md#dragging-a-divider) | ✓ | — | — |
| Master and detail page | A list next to the page of the selected item | [Master-detail](../../spec/layout.md#master-detail) | ✓ | — | — |
| Scroll area | A scrollable box with the themed scroll bars |  | ✓ | — | — |
| Scroll undershoot | A soft shadow at the edges while there is more to scroll | [Sideways scrolling](../../spec/layout.md#sideways-scrolling) | ✓ | — | — |
| Floating panel | A non-modal window inside the app, such as an inspector | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Banner | A clickable card that promotes content |  | ✓ | — | — |
| Carousel | Pages shown one at a time with previous and next buttons |  | ✓ | — | — |
| Draggable | A widget moved with the pointer or the arrow keys |  | ✓ | — | — |
| Watermark, diagonal clip | Decorative helpers: a faint mark behind content; a diagonal cut |  | ✓ | — | — |

## Window

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Title bar, window title bar | The app's bar with the window buttons in the system layout | [Window](../../spec/window.md) | ✓ | — | — |
| Header bar | A title bar holding the app's controls, as in GNOME apps | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Dialog title bar | A dialog's title and close button |  | ✓ | — | — |
| Status bar | The bar along the bottom of the window | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Window resize edges | Invisible resize borders and corners for a window without system decorations |  | ✓ | — | — |
| Appearance panel | The user's style, contrast, accent, roundness, density and decoration | [Platform](../../spec/platform.md) | ✓ | — | — |

## Lists and data

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| List box | A list the user selects from | [Grouped items](../../spec/collections.md#grouped-items), [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| Virtual list | A list of thousands of items that builds only the rows in view | [Grouped items](../../spec/collections.md#grouped-items), [Moving by pages](../../spec/collections.md#moving-by-pages), [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| Async list | Loads the items of a list page by page | [Loading by pages](../../spec/collections.md#loading-by-pages) | ✓ | — | — |
| Data table | A sortable table with fixed and flexible columns | [Table sort cycle](../../spec/widgets.md#table-sort-cycle), [column widths](../../spec/widgets.md#table-column-widths), [Double click](../../spec/collections.md#double-click), [Table columns](../../spec/widgets.md#table-columns) | ✓ | — | — |
| Tree view | A tree with open, selected and checked nodes | [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| JSON tree view | A tree of decoded JSON in the syntax colors |  | ✓ | — | — |
| Week schedule grid | A week of time slots, one value per slot | [Week schedule index](../../spec/widgets.md#week-schedule-index), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Sparkline | A small static chart of a series | [Sparkline statistics](../../spec/widgets.md#sparkline-statistics) | ✓ | — | — |
| Usage bar | How much of a quota is used | [Usage bar](../../spec/widgets.md#usage-bar) | ✓ | — | — |

## Feedback

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Alert | An inline message about a page or task, tinted by its type | [Alert stack](../../spec/widgets.md#alert-stack) | ✓ | — | — |
| Info box | A message box tinted by its type | [Information severity](../../spec/widgets.md#information-severity) | ✓ | — | — |
| Status badge | A small label tinted by its type, for the state of an item ([badges](feedback.md#badges)) |  | ✓ | — | — |
| Status pill | A compact label for the state of an item |  | ✓ | — | — |
| Status page | A centered message for an empty or failed page | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Progress indicator | Linear or circular progress |  | ✓ | — | — |
| Skeleton | Placeholder shapes while content loads |  | ✓ | — | — |
| Skeleton switcher | Shows a skeleton while loading, then fades to the content |  | ✓ | — | — |
| Toasts | Short messages over the app, with optional actions | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Tour | A guided tour that highlights parts of the window | [Tour card](../../spec/widgets.md#tour-card) | ✓ | — | — |

## Overlays

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Popover | A non-modal panel anchored to a control | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Hover card | Extra detail over an element while the pointer rests on it | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Sheet | A panel sliding in from an edge | [Sheet size](../../spec/adaptation.md#sheet-size) | ✓ | — | — |

## Text, code and media

| Component | Purpose | Rules | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Highlighted text | Text with the matches of a search emphasized | [Matches in a text](../../spec/search.md#matches-in-a-text) | ✓ | — | — |
| Marquee | Scrolls text that does not fit |  | ✓ | — | — |
| Timer text | A countdown or stopwatch in tabular figures | [Durations](../../spec/format.md#durations) | ✓ | — | — |
| Code block | Read-only highlighted code with a copy button | [Syntax highlighting](../../spec/syntax.md) | ✓ `oito2_ui_syntax` | — | — |
| Code editor | An editable code field with line numbers and markers |  | ✓ `oito2_ui_code_editor` | — | — |
| QR code | A QR code with the standard quiet zone | [QR codes](../../spec/qr.md) | ✓ | — | — |
| Avatar | A picture, initials or an icon for a person or thing | [Avatar fallback](../../spec/widgets.md#avatar-fallback) | ✓ | — | — |
| Avatar group | Overlapping avatars, with a "+N" bubble for the rest |  | ✓ | — | — |
| Placeholder icon | A decorative square for a missing picture |  | ✓ | — | — |
| Animated icon, swap | A drawn animated icon; an animated switch between two states |  | ✓ | — | — |
| Focus border | Draws the focus ring around a group of widgets |  | ✓ | — | — |

## Proposing a component

A new component starts as an issue that describes the need, the existing component it cannot be built from, and its behavior on pointer, touch and keyboard. Once accepted, it is added here with its status, and any rule that can be measured goes to the [behavior specification](../../spec/README.md) with conformance vectors.
