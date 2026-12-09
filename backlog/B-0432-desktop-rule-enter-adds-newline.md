# B-0432: On the desktop, a rule is added and edited in a drawer

Domain: app-ui
Kind: defect
Weight: blocks a release
Found: 2026-11-14, the M9 Windows walk (B-0401), `lib/features/settings/presentation/routing_rules_section.dart:957`
Related: B-0401, B-0427

## What happens

Settings › Routing on the advanced desktop: the always-open input row has no Add control and adds on
Enter (`onSubmitted`). Its value field is a `GlitchFieldType.config`, multi-line since 36b50db9 (to show a
long value whole), so a real Enter or Ctrl+Enter from a hardware keyboard inserts a newline and nothing
is added — for every type and every action, Server included. Rules can be added on the desktop only
through the Text editor, or by editing an existing row. The tests drive
`receiveAction(TextInputAction.done)`, which a desktop keyboard never sends to a multi-line field.

The row's draft (a typed `process:` with its type) also stays when another group is selected.

In the rule form, the server select under Action sits against the Block / Direct / Proxy / Server
segments with no gap (the person, 2026-11-14).

## What should happen

The person, 2026-11-14: adding a rule on the desktop belongs in a drawer. The desktop takes the phone's
rule form (Type, Value, Action, Route to and the app picker as steps of the one panel) as a drawer, from
an «Add rule» control as the phone has, and a row's edit opens the same drawer with the rule. The
always-open input row goes, with its Enter handling. The server select stands apart from the Action
segments by the form's own spacing. K16 on the pages moves with it.

## How to see it

Windows, advanced shell, Settings › Routing, a user group: type `example.com`, press Enter. The field
gains a second line; the rules count is unchanged.

## Evidence

The walk's screenshots 12.png and 13.png in the session scratchpad's `B-0401-qa/` («All 6» unchanged).

## Card
Goal: On the desktop a rule is added and edited in a drawer holding the phone's rule form, and the always-open input row is gone.
Out of scope: the Text editor; the toast's wording when several rules are removed (B-0433); DNS, Geo files and Applies to as panels (B-0438).
Domains: app-ui — `routing_rules_section.dart` (the desktop's «Add rule» and edit open the drawer; `_RuleInputRow` deleted), `rule_form_sheet.dart` and its steps shown as a drawer on the desktop; design — K16's desktop frames on the pages and the digest.
Contract: none
Design: K16 (`design/cross-platform/kit-settings-routing.jsx`), the phone's form NM24-NM26 as the drawer's content; the drawer is F6's desktop container. The pages win where they disagree, and they are changed here for the desktop.
Copy: none expected («Add rule» exists); say if one is needed.
Flows: the routing screen on Windows and the phone through its main actions (add one rule of each Action, Server through Route to, by app, edit, delete), walked by the coordinator's QA after the merge.
Done when: widget tests add a rule of each Action and edit one through the drawer in the desktop shell, with real taps and a real Enter where a field submits; the phone's tests unchanged; `flutter analyze` clean; the routing goldens redrawn only where the desktop row became the drawer, each moved image opened.
Base: oss at the coordinator's brief

## Done

7caeda6a..af6bf773: the desktop adds and edits a rule in a drawer holding the phone's form, the input row deleted; a value never holds a line break and Enter adds on the desktop; `showRouteTo` deleted. Walked on the M9 walk at d2ca2b6a (phone and Windows, 2026-11-14): each Action, Server through Route to, by app, edit, delete, Enter, Server without a target. The process step's list sitting in half the drawer went to B-0447.
