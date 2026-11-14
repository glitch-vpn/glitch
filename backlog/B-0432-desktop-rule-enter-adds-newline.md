# B-0432: On the desktop, Enter in a rule's value adds a newline and no rule

Domain: app-ui
Kind: defect
Weight: blocks a release
Found: 2026-11-14, the M9 Windows walk (B-0401), `lib/features/settings/presentation/routing_rules_section.dart:957`
Related: B-0401, B-0427

## What happens

Settings › Routing on the advanced desktop: the always-open input row has no Add control and adds on
Enter (`onSubmitted`). Its value field is a `GlitchFieldType.config`, multi-line since 2b1a070b (to show a
long value whole), so a real Enter or Ctrl+Enter from a hardware keyboard inserts a newline and nothing
is added — for every type and every action, Server included. Rules can be added on the desktop only
through the Text editor, or by editing an existing row. The tests drive
`receiveAction(TextInputAction.done)`, which a desktop keyboard never sends to a multi-line field.

The row's draft (a typed `process:` with its type) also stays when another group is selected.

## What should happen

K16 on the pages: «Enter adds» (`design/cross-platform/kit-settings-routing.jsx:1526`, `:1983`), and with
Server chosen and no target, Enter does not add. A value never holds a newline: it still wraps to show
a long value whole. The draft belongs to its group: selecting another group starts an empty row.

## How to see it

Windows, advanced shell, Settings › Routing, a user group: type `example.com`, press Enter. The field
gains a second line; the rules count is unchanged.

## Evidence

The walk's screenshots 12.png and 13.png in the session scratchpad's `B-0401-qa/` («All 6» unchanged).

## Card
Goal: On the desktop, Enter in the rules input row adds the rule, as the pages say, and the row starts empty in another group.
Out of scope: the phone's form (it adds from its Add button); the Text editor; the toast's wording when several rules are removed.
Domains: app-ui — the rules input row's value field and its key handling in `routing_rules_section.dart`, and `GlitchField` only if the config type needs a way to submit on Enter.
Contract: none
Design: K16's input row, `design/cross-platform/kit-settings-routing.jsx:1526` and the note at `:1983`: Enter adds; with Server and no target Enter does not add; edit ends with × and ✓.
Copy: none
Flows: the routing screen on Windows through its main actions, walked by the coordinator's QA after the merge.
Done when: a widget test sends a real Enter key event (`tester.sendKeyEvent(LogicalKeyboardKey.enter)`) to the focused value field on the desktop and the rule is added, failing before the fix; Enter with Server and no target adds nothing; a pasted value with a newline holds none; switching group empties the row; `flutter analyze` clean; the settings and routing goldens unchanged unless the design moved them.
Base: oss at 5a59c947
