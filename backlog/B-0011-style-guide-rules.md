# B-0011: Land the style guide's new rules, corrected

Domain: repo
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W18)
Related: B-0009

## What happens

The uncommitted `docs/code-style.md` adds four rules: §2.6, a design number no widget owns goes on the
domain value it describes (`ShellMode.frame`); §3.4a, a palette a second widget needs is a function
(`protocolAccent`); §3.5, a fact the whole tree needs arrives in an `InheritedWidget` above
`MaterialApp`, and reads assert; §3.6, a widget takes a platform action as a callback and never imports
a plugin. §1.5 moves the 180 ms owner from the rail to `glitch_expandable_card`.

## What should happen

Land the rules, after fixing what is stale inside them: line 458's `gapTight => 10` example (`gapTight`
is gone); lines 327 and 674 citing `add_config_sheet.dart`, which the uncommitted work deletes; and
§3.5 against the five `core/ui` widgets that read `context.shellMode` (B-0009). The comment references
to CLAUDE.md sections were repointed to the domain files on 2026-10-20 and stay as they are.
