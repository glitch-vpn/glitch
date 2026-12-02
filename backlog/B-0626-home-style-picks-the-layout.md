# B-0626: Home's style, not the usage mode, picks Home's layout

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the coordinator, splitting the build of B-0618
Related: B-0618, B-0624, B-0625

## Card
Goal: Home's layout follows Home style alone: Button the big connect, List Home with Play, Table the
servers table on the desktop. The usage mode reveals the advanced settings and changes no layout: the
desktop shows the Info tab in both modes, and the window's default size and the empty Home follow the
style.
Out of scope: the Settings rows (B-0625); the looks (B-0627); renaming the shell modes.
Domains: app-ui — `shell_mode_provider.dart` (the desktop's Advanced shell from Table, not from
`desktopAdvanced`), `PlayHomeLayout.of` (List under either mode), `ShellDestination.of` (Info on the
desktop in both), the window's default size and the empty state (`empty_state.dart`) by the style;
`routingDepthOf` and the advanced settings rows keep reading the mode.
Contract: B-0624's `homeStyleProvider`.
Design: K43's rules and K42; the desktop's Info tab as the Advanced shell draws it. The pages win.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests show each style's Home on each shell under both modes, Info on the desktop in both, the
window size and the empty Home per style; goldens that moved redrawn and looked at; `flutter analyze`
clean; areas `--check` and the area tests pass; `docs/map/app-ui.md` and `data.md` say what is true.
Base: oss at the merge of B-0625

## Done
5d86e0390 … 9527168e3 — `shellModeProvider` takes the desktop's Table shell from Home style, not from the
usage mode; one `deviceShellProvider` (TV, else a desktop window, else mobile) feeds both it and
`homeStyleProvider`; Info is on both desktop shells; the window's size, the empty Home and Home with
Play's gate follow the shell; the Settings page and the advanced rows follow the usage mode. Goldens that
moved (Info in the simple rail, among others) wait for the batch pass, and Info at the simple window's
744 has not been looked at yet.

## Cost
- domain-dev, Sonnet: 194k tokens, 115 tool calls, 37 min with its review round (one device rule, docs).
- The coordinator folded two commits that failed analyze on their own; merged by `tool/merge_task.dart`.
