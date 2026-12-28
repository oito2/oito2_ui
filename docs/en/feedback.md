# Feedback and dialogs

🌐 **Language:** English · [Português](../pt-br/feedback.md)

An app tells the user what happened, what is happening and what needs their attention, with the lightest channel that does the job. Interrupting is the last resort.

## Choosing a channel

| Channel | Use it for | Behavior |
|---|---|---|
| **Toast** | The result of an action the user just took, with an optional action such as Undo | Floats over the content, closes on its own after 4 seconds (`motion.delay.toast`; the timer pauses while the pointer or the focus is on it), and can be dismissed; a loading toast stays until it is updated |
| **Alert** | A state of the page or the task that lasts: offline, a sync conflict, a trial that ends | Inline at the top of the page or pane, tinted by its type (information, success, warning, danger); stays until the state changes or the user dismisses it; warnings and dangers are announced |
| **Dialog** | A decision the user must make before going on, such as an action that cannot be undone | Modal; see [Dialogs](#dialogs) |
| **Status page** | A page or pane with nothing to show: empty, no results, failed to load | Fills the area, with what happened and what to do next |
| **System notification** | Something the user should know while the app is not in front: a finished download, a message | Through the system; respects Do Not Disturb |
| **Badge** | The number of new items that need the user, such as unread messages | On the navigation item or the app icon |
| **Progress** | Work that takes more than a second | A bar for one task with a known size, a spinner otherwise; in place, or in a toast for work in the background |

- Use one channel per event: a toast and a notification for the same thing is noise.
- A toast for background work shows only while the window has focus; otherwise, use a system notification.
- A danger alert is for errors that block the user. A failed action the user can retry is a toast with a "Try again" action.

## Dialogs

- The **title** says the decision in a short sentence, without a final period unless it is a question: "Delete 3 files permanently?". The **message** below says the consequence, in full sentences: "You can't undo this."
- The **buttons** name the action with a verb, never "OK" or "Yes": "Delete", "Discard", "Save". Cancel is "Cancel".
- **Order:** the button that goes ahead is last, at the end side; Cancel (or the safe choice, such as "Keep editing") is right before it; other choices come before Cancel; a button that doesn't close the dialog, such as Help, is at the start side.
- A dialog has at most **one** emphasized button: the action that goes ahead, filled; when that action destroys something, it is filled in the danger color.
- **Focus:** a dialog opens with the focus on its emphasized button, unless one of its buttons destroys something (deletes, discards changes): then the focus is on Cancel or the safe choice, so Enter never destroys anything by accident. Escape is Cancel.
- Prefer [undo](user-workflow.md#undo-instead-of-asking) to a confirmation dialog whenever the action can be reversed.
- A dialog for a task that takes more than a few seconds, or that has more than a handful of fields, SHOULD be a page or a [sheet](layout.md#dialogs-and-sheets) instead.

## Notifications

- A notification has a title that says what happened, in a short sentence without a final period ("Download finished"), and a body with the detail ("photos.zip, 1.2 GB").
- Its icon is the app's, or an image that identifies the source, such as a contact's avatar.
- Use the system's default sound, or none; never repeat or escalate a notification to get attention.
- The system's Do Not Disturb and per-app settings decide whether notifications show. An app doesn't add its own global switch; it MAY link to the system's notification settings.

## Badges

A **count badge** shows a number; a **status badge** (the [catalog](components.md#feedback)'s Status badge) is a tinted label for the state of an item, such as "Beta" or "Failed", and follows the [status colors](color.md#status-colors).

- A count badge counts items that are **new and need the user** since they last looked: unread messages, pending invitations.
- It never shows totals or counts that rarely change, such as the number of files in a folder.
- It disappears when the user has seen the items, not only when they act on them.
- Above 99, it shows "99+".
- A counter next to a sidebar item is not a count badge: it MAY show a total, such as the number of items in a folder, and has no limit.
