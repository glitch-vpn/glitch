# B-0002: Files written under the old formatter are rewritten by the current one

Domain: repo, every domain the files belong to
Kind: debt
Weight: gets in the way
Found: 2026-08-17, backlog "the tree is not dart format-clean"; measured again 2026-10-20 (the uncommitted work's analysis, W19)
Related: B-0003

## What happens

Dart 3.12's formatter uses tall style, where a trailing comma no longer forces a split. Files written
under the pre-3.7 formatter are rejoined the moment anyone formats them, so every diff that touches one
carries formatting churn it did not mean. The uncommitted work holds 13 files whose change is
formatting alone: `timestamp_format`, `response_policy`, `installed_apps_source`,
`rule_draft_controller` and nine tests, the whole `subscription_conformance_test.dart` diff among them.

## What should happen

One commit that formats the tree and touches nothing else, landed before any other unit of the
uncommitted work. Take the 13 format-only files from the working tree as they stand; then
`dart format lib test` over the rest, and check the diff holds no change of substance. After it,
re-diff the other units so their diffs carry only substance.

## How to see it

Format a copy of `HEAD` and a copy of the working tree in the scratchpad and diff the two.

## Done

`eaef322`: 22 files formatted, nothing else. The 13 the card named match the uncommitted versions byte for byte.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | low | 64k | 12 | 2.5 | 0 (read whole by the coordinator) |
