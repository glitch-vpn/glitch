# B-0431: The whole golden suite runs out of memory in one process on Windows

Domain: repo
Kind: debt
Weight: gets in the way
Found: 2026-11-14, the B-0426 agent, `flutter test test/golden`
Related: none

## What happens

`flutter test test/golden` in one run exits with an out-of-memory crash on this Windows machine, so the
suite is run in batches of about eight files. A long run can also leave `flutter_tester` processes
behind that hold `build/native_assets/windows/sqlite3mc.dll`, and the next `flutter test` in that tree
fails with "Flutter failed to delete file" until they are stopped by id.

## What should happen

The golden suite runs in one command, as the `task` skill's merge step asks, and a finished run leaves
no tester process behind.

## How to see it

On Windows 11, from a worktree: `flutter test test/golden`. Then `Get-Process flutter_tester`.

## Evidence

The B-0426 agent ran the suite in six batches of eight files after the single run crashed, and stopped
three stale `flutter_tester` processes of its own worktree.

## Notes

Suspected: images held across tests in one isolate (each suite pumps many 1180x730 frames in four
variants), or `--concurrency` defaulting to the core count with each tester's own heap. Not measured.
`windows-host`, *Two test runs share one native library*, covers the lock between two concurrent runs,
not a process left after one.

2026-11-14, the coordinator: the non-golden suite (`flutter test` over every test folder but `golden`) also ran out
of memory twice while two agents ran their own tests in other worktrees: two files failed to load with
`Out of memory` from `flutter_tester` (crash while compiling `RenderObjectSemantics.markNeedsUpdate`), the run then
crawled at one test per 45 s. Each tester at the default concurrency holds its own heap; the whole suite wants
a quiet machine or a lower `--concurrency`.

## Card

Goal: The golden suite runs as one `flutter test test/golden` on Windows, and a finished run leaves no tester process.
Out of scope: a second test run in another worktree; redrawing any image.
Domains: repo, the Windows test-runner cap. app-ui, the note of that cap beside the golden suites.
Contract: none
Design: none
Copy: none
Flows: none
Done when: `flutter test test/golden` exits 0 with no PNG changed, and the peak memory is recorded.
Base: oss at db0e2b634

## Done, 2026-11-20

Windows runs four test files at once (`dart_test.yaml`, 49e3c0b7). The runner's default is half the processors, ten on this machine. A golden tester holds about 250 MB and the compiler about 750 MB; images are not kept from one comparison to the next.

Before the cap, `flutter test test/golden` passed: 972 tests, peak 3561 MB private across the test processes, 10 testers, none left afterwards, no PNG changed. Commit charge free during that run stayed above 9 GB. The same command had crashed on 2026-11-14, when less room was free, and the suite was then run in batches of about eight files.

After the cap, the same command with no other flag passed: 972 tests, peak 1990 MB private, 4 testers, none left afterwards, no PNG changed. One sample in the trace summed unrelated processes and is not that peak. The run took about as long as the uncapped one, because files are still compiled one at a time.

## Cost

The coordinating session made the change. No agent.
