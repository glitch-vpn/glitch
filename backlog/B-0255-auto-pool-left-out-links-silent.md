# B-0255: Auto across all providers leaves out the links its engine cannot carry without saying so

Domain: app-ui, copy
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the build of B-0250
Related: B-0250

## What happens

Under Auto across all providers the connect keeps one engine for the whole pool and leaves out the
links that engine cannot carry (`HomeState.leftOut`); nothing on screen says how many were left out or
which.

## What should happen

The pages draw where a pool's left-out links are named (a line under the Auto row or the status, with
the count, and the links by name on demand), the copywriter writes it in six locales, and the home
shows it.

## Frames and copy, 2026-10-28

Pages: SS6, SP4, SM8 (flow S step 8) — a line under the Auto row, body-s `muted-fg`, with a disclosure
listing the left-out servers (flag, name, K8 protocol line). Copy approved (т55): EN «1 server left out»
/ «$n servers left out», RU «Исключён 1 сервер» / «Исключено $n сервера» (few) / «Исключено $n серверов»
(many, zero).

## Done

784920e9, 4ef83e4d, 20f44247: under Auto across all providers, the picker (drawer, sheet) and the advanced
table draw «N servers left out» under the Auto row, collapsed, opening to the left-out servers; no line
when the pool's engine carries every link. The set is the connect's own (`connectPoolFor` then
`narrowToEngine`, over the build's engines), and the Auto caption names the strategy of that same engine.
Six goldens; whole suite green (3037).
