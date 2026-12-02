# B-0614: The TV says nothing when an added server is already in the group

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-12-01, the qa walk of B-0608
Related: B-0469, B-0609

## What happens

Adding a server that is already in the group shows «Уже в группе» in a toast on Windows; on the TV the
add ends with no toast at all. Not checked against the design.

## What should happen

The TV tells the outcome of an add as the other shells do, or the design says why it does not.

## How to see it

On the stick, add a single link already in My servers through Type a link (TV20).

## Card
Goal: An add on the TV tells its outcome in a toast as the other shells do — «Уже в группе» for a server
already in the group, and the counts of an add of several.
Out of scope: the separator between the parts of the outcome (B-0609); new strings.
Domains: app-ui — the TV's add (TV20, Type a link, over TV18) and where its outcome is shown.
Contract: none. One mechanism: the outcome message the phone and Windows show
(`_outcomeMessage` in `add_config_panel.dart`) is the TV's too.
Design: K34-tv-link.rules.md and K34-tv-link-typing.rules.md (TV20); the TV toast from B-0608. The
pages win where they disagree.
Copy: none — the strings exist.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: the cause is named; a test that fails without the fix shows the TV's add of a link already in
My servers raises the toast; `flutter analyze` clean, areas `--check` and the area tests pass; on the
stick, Type a link with a link already in My servers shows «Уже в группе».
Base: oss at 0082d7ae1
