# User workflow

🌐 **Language:** English · [Português](../pt-br/user-workflow.md)

An OITO2 app respects the user's time and work: it opens ready to use, remembers where the user was, never loses what they did, and gets out of the way when they leave. These rules cover the life of an app from the first launch to closing it.

## First launch

- The app MUST open straight to its main window. No setup wizard and no dialog before the window: anything the app can decide, it decides with a sensible default, and anything it can ask the system for (the user's name, language, location, theme) it takes from the system.
- When the app needs something before it is useful, such as a folder of music or an account, the main window shows a **welcome page**: a [status page](components.md#feedback) with a short line on the situation and one action per way forward, each with a name and a one-line description ("Choose a folder" — "Load music from a folder on this computer or a network").
- Long work at first launch, such as indexing a library, runs in the background while the window is already usable; what depends on it shows a progress indicator and is disabled until it is ready.
- Clearing the app's data brings back the first-launch state, welcome page included.

## Launching

- No splash screen. The window appears at once, with placeholders ([skeletons](components.md#feedback)) for content that is still loading.
- The app MUST restore where the user was: the window size and position, the open view and selection, the scroll position, and the cursor in a document.
- With no content to show, the app shows a status page with what the user can do next ("No projects yet" and a "New project" button), not an empty area.

## Undo instead of asking

Asking "Are you sure?" interrupts every time and protects badly, because users learn to confirm without reading. Undo protects better and costs nothing when the action was intended.

- An action that can be reversed MUST happen at once and offer **Undo**: a [toast](feedback.md#choosing-a-channel) that names what happened ("3 files moved to the trash") with an Undo button, and the primary modifier with Z (`Mod+Z`) where the app has an undo history.
- A deletion moves things to the trash or hides them until the toast is gone, so Undo can bring them back; the action completes even if the window closes meanwhile.
- Ask for confirmation only when the action cannot be undone, such as emptying the trash or overwriting a file outside the app, and then follow the [dialog rules](feedback.md#dialogs).

## Saving

- Preferences and settings apply as soon as they are changed. A settings page has no Save or Apply button, and its dialog or page is not modal, so the effect shows behind it while the user changes it.
- An app that edits documents SHOULD save them automatically, keep the undo history across launches where it can, and offer explicit saving only where the user chooses a file name and place.

## Unsaved changes

Where work can't be saved automatically, such as a form sent to a server, leaving it MUST NOT drop the changes silently.

- Leaving a page, picking another item in a [master-detail](../../spec/layout.md#master-detail) page or closing the window with unsaved changes asks first, with "Discard", "Keep editing" and, when the changes can be saved, "Save", in that order.
- "Keep editing" has the initial focus, so Enter never drops the changes, and dismissing the dialog keeps editing.
- When saving fails, the user stays on the page with the changes intact. The exact rules, also for a page with several forms: [Leaving with unsaved changes](../../spec/forms.md#leaving-with-unsaved-changes).

## Closing

- Closing the window closes the app, or hides it while it finishes work the user started (a download, a copy, an export); it never just minimizes. The app quits as soon as that work is done.
- Opening the app again while that work runs shows the window as it would have been, with the work's progress.
- Closing keeps everything the next launch restores (see [Launching](#launching)).

## Background work

- Work the user started keeps running when the window closes, as above; work that repeats, such as fetching mail, belongs to a background service, not to an open window.
- When background work ends, tell the user only if they wouldn't notice otherwise, such as a finished download or a failed sync, and only with the [right channel](feedback.md#choosing-a-channel): a toast while the window has focus, a system notification when it doesn't.
