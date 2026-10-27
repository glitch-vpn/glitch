# B-0296: Some links the core refuses are still saved

Domain: data
Kind: defect
Weight: cosmetic
Found: 2026-10-27, a security review's sweep of link authorities against Go's `url.Parse`
Related: B-0210
Milestone: B-0067 (M1)

## What happens

`link_syntax.dart` promises that a link the core refuses is never saved. A sweep of 96,419 authorities
found 4,245 whose host holds a character Go's `url.Parse` refuses in a host (`^`, `` ` ``, `{` and the
like) that `parseLink` accepts and saves, and 14,635 with a non-UTF-8 escape (`%80`–`%FF`) whose stored
spelling differs from Go's `Hostname()`.

## What should happen

`hasWellFormedAuthority` refuses every host character Go refuses, and a non-UTF-8 escape is either
refused or stored in Go's spelling; the sweep against `url.Parse` runs as a test over that alphabet.

## Done

5b2f35bc: `hasWellFormedAuthority` follows Go's `url.Parse` for the whole authority — host characters,
escapes (only `%25` of an ASCII byte; a host's escaped bytes must decode as UTF-8, else refused),
brackets and zone ids, the port suffix, and the userinfo as `validUserinfo` reads it; the plain ss
host takes the same rule. `link_host_grammar_test.dart` holds Go's verdicts over the ASCII alphabet in
three host contexts, all 256 escapes, multi-byte sequences and userinfo cases. Whole suite green (2836).
