# B-0232: A delivered profile's geo files are fetched only when the user refreshes them in Settings

Domain: data
Kind: defect
Weight: blocks a release
Found: 2026-10-21, the conformance suites of routing.md and geo.md
Related: B-0081, B-0082
Milestone: B-0067 (M1)
Size: S

## What happens

The only caller of `refreshSource` is `geo_settings_controller`; `buildAssets` needs an already-fetched
source. A delivered profile's file is not fetched, its tags stay unchecked, and nothing re-checks a file
on an interval. geo.md says import checks the tags and the client re-checks on its own interval.

## What should happen

A profile's arrival fetches the files it names (in the background, with the 40 MB ceiling), the check
runs on that file, and the files are re-checked on an interval with their validators.

## Notes, 2026-10-21

Built on branch `hold/b0232-geo-fetch-on-arrival` (`GeoGroupFetcher`: a provider's refresh fetches its
group's files, the scheduler's tick re-checks the user's group's files older than 12 hours, a geo URL
edit fetches at once). Held: CLAUDE.md's hard rules list only «geo databases from addresses the user can
change» among the traffic the app starts on its own, and a provider's geo address is not the user's to
change. Waiting on the person: allow it and reword the hard rule, or keep provider files on the user's
tap and correct geo.md. Also: `applyRoutingMerge` has no caller yet; whoever wires it calls
`scheduleUserGroup()`.

## Closed, 2026-10-23

Decision: allow automatic fetching of an enabled provider's routing profile geo addresses (held to the
same origin rules as autorouting); `CLAUDE.md` hard rules updated and `hold/b0232-geo-fetch-on-arrival`
(`9d6109d`) landed on `oss`.

## Done

The person allowed it on 2026-10-26 (CLAUDE.md's hard rule reworded). `GeoGroupFetcher`: a provider's refresh fetches its group's files, the refresh scheduler's tick re-checks the user's group's files older than 12 hours, a geo URL edit fetches at once; a switched-off group fetches nothing; a failure keeps the held file.
