# Forms

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules say when a form shows its errors, where the focus goes and how leaving a page with unsaved changes works. They depend on the input and the focus, so there are no conformance vectors; each SDK checks them with widget tests. How errors are written is in the guidelines ([Content](../docs/en/content.md)), and so are the choices the user gets before leaving ([Unsaved changes](../docs/en/user-workflow.md#unsaved-changes)).

## Validation

**Rules**

1. A field MUST NOT show an error before the user leaves it or submits the form.
2. When a field loses the focus, it MUST show its error, if it has one, even when the user typed nothing in it.
3. From then on, the error MUST follow the value: it changes or goes away as the user types.
4. Submitting MUST validate every field. When all of them are valid, the form runs its action.
5. When some field is invalid, the form MUST NOT run its action. Every invalid field MUST show its error, the first one in reading order MUST take the focus and scroll into view, and the number of errors MUST be announced with the text `formErrorCount`.
6. After a submission with errors, every field MUST show its error at once, also while it is being edited, until the form is reset.
7. Resetting the form MUST put every field back to its clean value and hide the errors, as before the first submission.
8. A form has unsaved changes while the value of some field differs from its clean value: the initial value, or the one last saved. Going back to that value by hand MUST leave the field unchanged again.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/form.dart`, `Oito2FormController`

## Error summary

A long form shows its errors together at the top, so the user sees how many are left and reaches each one.

**Rules**

1. The summary MUST show after a submission with errors, and MUST go away when no error is left or the form is reset.
2. It is an alert of the `danger` type with the title `formErrorSummary`, which counts the errors left, and one link for each, in reading order.
3. A link shows the error with the name of its field, as the text `labelledError` writes them, or the error alone when the field has no name. The list MUST follow the values: an error leaves it as soon as it is fixed.
4. Choosing a link MUST scroll its field into view and focus it. Assistive technologies read the hint `goToField`.
5. The summary does not take the focus: after the submission, it goes to the first invalid field.
6. A form whose fields all fit in view MAY leave the summary out.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/form.dart`, `Oito2FormErrorSummary`

## Leaving with unsaved changes

A guard is a part of the app, such as a form, that asks before the user leaves it with unsaved changes. A page or a window may hold more than one.

**Rules**

1. Leaving MUST ask only the guards that have unsaved changes, one at a time, from the last one registered to the first.
2. The first guard that refuses MUST stop the leaving: the others are not asked, and nothing is discarded.
3. A guard allows leaving when the user discards the changes, or when saving them succeeds. It refuses when the user keeps editing or dismisses the dialog.
4. When saving fails, by an invalid form or by an error, the guard MUST refuse, and the user stays on the page with the changes intact.
5. While a guard is asking, another attempt to leave MUST be refused, without a second dialog.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/unsaved_changes.dart`, `Oito2UnsavedChangesController`
