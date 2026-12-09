# B-0557: build_runner stalls in the main checkout, and every doc passes it a flag it ignores

Domain: repo
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the QA walks of B-0473 (parts 2b-ii and 3b at 453a6e0b, part 3a-ii at c0a70dcf)
Related: none

## What happens

1. `dart run build_runner build --delete-conflicting-outputs` run in the main checkout
   (`F:\projects\Glitch-VPN\mobile`) stops about 6 s in, after
   `riverpod_generator … lib/app/receive_from_tv/receiving_link_opener.dart`, with almost no CPU, and
   does not finish: seen in four runs across two walks, one left for 60 minutes. The same command in a
   fresh worktree of the same content finished with exit 0 each time (the merge checks of B-0473).
2. build_runner prints «These options have been removed and were ignored: --delete-conflicting-outputs».
   CLAUDE.md (the generator table and Commands), the `codegen`, `merge-parallel-work` and `release`
   skills and `docs/qa/agent-flows.md` (*Before any flow*) all pass it.

## What should happen

1. build_runner finishes in the main checkout as in a worktree.
2. The docs give the command build_runner takes today, and say how it now handles conflicting outputs.

## How to see it

From the main checkout: `dart run build_runner build --delete-conflicting-outputs`, and watch it stop
after `receiving_link_opener.dart`.

## Evidence

2026-11-26, B-0577's QA walk: `dart run build_runner build --delete-conflicting-outputs` in the main checkout sat 14 minutes at almost no CPU after writing `app_exit.g.dart`; the same command in a fresh worktree of the same commit finished in 74 s («wrote 2024 outputs»).

## Notes

Suspected for 1: state under the main checkout's `.dart_tool/build` (a lock or a cache from an
interrupted run), or a process holding a file there (an analysis server, a `dartvm` left by an
earlier run). Not ruled out: the walks ran it while a Flutter build or run was active in the same
checkout. Compare with `.dart_tool/build` moved aside.
