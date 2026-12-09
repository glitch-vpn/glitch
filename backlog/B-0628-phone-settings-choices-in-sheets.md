# B-0628: On the phone, App theme, Interface scale and Mimic to app open in a sheet

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the person
Related: B-0618, B-0625

## What happens

On the phone, Settings › Interface draws App theme's swatches, Interface scale's slider and Mimic to
app's tiles inline in the list, as K43's tiles were before the person's review.

## What should happen

The person, 2026-12-02: «Настройки "Тема", "Масштаб" и "Маскировка под приложение" — нужно тоже убрать
в шит на мобиле, на десктопе можно оставить на экране.» Each becomes a value row that opens its choice in
a sheet on the phone, as Home style and Connect button do (K43; the rule «A setting's own controls»); the
desktop keeps them inline.

## Notes

The person approved the round (q71, 2026-12-02): on the phone App theme opens four choice rows with a
swatch and a name (NM56), Interface scale four rows with «Aa» at each size, closing before the app
rescales (NM57, NM58), Mimic to app its 96-wide tiles (NM59, NM60); on the desktop K43's tiles stand
inline and the drawers NS19 and NS20 are gone, and Interface scale is a 160-wide select that closes
before the app rescales (NS17, NS18, NP37, NS21). The rule: the input decides — a touch shell opens a
short choice in a sheet, the desktop keeps it inline while its tiles fit one row.

## Card
Goal: Settings follows the approved B-0628 round on every shell: on a touch shell App theme, Interface
scale and Mimic to app are value rows opening their sheets, as Home style and Connect button already do;
on the desktop Home style and Connect button stand inline as tiles (no drawer) and Interface scale is a
select; on the TV Connect button chooses in place (TV119, TV120).
Out of scope: Home's layout by style (B-0626); the looks (B-0627); goldens outside these frames (the
batch pass).
Domains: app-ui — `settings_blocks.dart`, `desktop_settings.dart`, `home_style_rows.dart` (the desktop
drawers `showHomeStylePanel` / `showConnectLookPanel` go on the desktop, kept for the phone's sheets),
the theme, scale and mimic rows, the TV's Interface list; the scale applies only after its sheet or select
has closed, so nothing moves under the hand.
Contract: B-0624's providers and setters; the existing theme, scale and mimic settings.
Design: K14 (rules «Строка и шторка на телефоне (B-0628)» and «Масштаб: выбор, который не двигается под
рукой»), K43; frames NM52–NM60, NS17, NS18, NP37, NS21, TV119, TV120. The pages win.
Copy: none new; Mimic's description moves from its row into its sheet.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: widget tests for each row and its sheet or select, the scale applied after close, the desktop
tiles inline, the TV's in-place choice; goldens for the frames above only, looked at; the design index
regenerated; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden` pass.
Base: oss at the merge of B-0627

## Done
ab07eca02 … 0fe9cf6a9 — on a touch shell App theme (choice rows with swatches), Interface scale («Aa» rows,
written after the sheet has gone) and Mimic to app (its tiles, a confirm over the sheet) open in sheets; on
the desktop Home style and Connect button stand inline and the drawers are gone, and Interface scale is a
select that writes after its list closes; on the TV Connect button chooses in place (TV119, TV120). NM58,
the app at 1.25, has no golden: the harness cannot scale the root. The goldens this moved elsewhere wait
for the batch pass.

## Cost
- designer, Opus: 298k tokens, 140 tool calls, 18 min, with the desktop and scale points added mid-run.
- domain-dev, Sonnet: 316k tokens, 176 tool calls, 30 min.
- The coordinator moved two lines between commits so each passed the areas check alone; merged by
  `tool/merge_task.dart`, its first real run.
