# B-0427: The phone's rule form loses its rule when Route to or the app picker opens

Domain: app-ui
Kind: defect
Weight: blocks a release
Found: 2026-11-14, the person (a rule «through a server» was never added)
Milestone: B-0401 (M9)

## What happens

On the phone, the rule form (`showRuleForm`) opened Route to and the app picker as second panels; the app
keeps one sheet or drawer at a time (`_pushPanel`), so opening one closed the form and disposed its draft, and
the pick went into the disposed draft: the rule was never added. Not a regression of M9 — the nested call came
with da3eb7ee.

## What should happen

Route to and the app picker are steps inside the rule form's own sheet; back returns to the draft.

## Done

7e01e3f4 (Route to as `RouteToFlow`, a step of the sheet) and 877c15ee (the app picker as `appPickerContent`),
each with a test that failed first. No other panel opens a panel from inside its content.
