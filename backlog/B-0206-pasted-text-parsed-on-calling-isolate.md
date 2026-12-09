# B-0206: Pasted text and a link from outside are parsed where they are handed in, with no size limit

Domain: data
Kind: debt
Weight: gets in the way
Found: 2026-10-21, B-0028's builder, `lib/data/sources/import_link.dart:101` (`_carriesConfig`) and `lib/data/repositories/config_repository.dart:114` (`addConfigs`)
Related: B-0006, B-0028, B-0022
Milestone: B-0067 (M1)
Size: S

## What happens

A subscription body is parsed on a worker isolate and capped at 8 MB. Pasted text and a deep link's
payload go through `parseConfigBlob` on whatever isolate calls it, with no size limit: a paste nested
about 4000 levels costs up to about 300 ms there, and a large one more.

## What should happen

Pasted and linked payloads are parsed on a worker with a size cap, as a subscription body is.

## Notes

Which isolate the screens call these from was not checked.

## Done

bf6fc46: A paste and a link's payload are parsed on a worker under the body's 8 MB cap (`payload_limit.dart`).
