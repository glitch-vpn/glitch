# B-0684: Make the app's repository public, before v1

Domain: repo, release
Kind: decision
Weight: gets in the way
Found: 2026-12-08, the person (free CI for public repositories; «до v1 можем сделать паблик»)
Related: B-0647, B-0014, B-0158, B-0159

## What happens
The app's repository is private. GitHub Actions on a private repository has a monthly quota (2,000 minutes, Windows
counted twice), so the merge's full suite runs on this machine instead, about 25 minutes that block every other heavy
job (B-0672's builders waited on it, 2026-12-08). The sibling repositories (libglitchcore, glitch_vpn_core_plugin,
the tun2socks fork) are already public. The product names its source as `github.com/glitch-vpn/glitch-client`.

## What should happen
The repository goes public before v1, once the steps below are done, each ticked here with its commit or link. The
release-only items stay on B-0647 (licences, Google Play, the first tag).

1. Audit, read-only, on this machine:
   - secrets across the whole history and every branch (gitleaks or trufflehog), not only the tree;
   - no card from `backlog/private/` ever committed, nor `AGENTS.local.md`, `.env*`, `key.properties`, `local.properties`;
   - the public cards and walk notes read for what the person does not want shown (their provider's link, real
     addresses from the test devices are allowed by `AGENTS.local.md` but not wanted public by default);
   - the repository's weight (B-0647: 1.07 GiB packed, 411 MB of historical goldens).
2. History, decided with the person (B-0647's rule): edited where something must not go public (`git filter-repo` on
   those commits or paths), or an early stretch collapsed up to a point the cards do not cite; the hashes the cards
   cite mapped to the new ones. A secret found is rotated whatever happens to the history.
3. The branches: `oss` becomes the public `main` (AGENTS.md: «main stays untouched until the cut-over»), the default
   branch; old task branches pruned; branch protection on `main` (the merge's checks required).
4. CI for a public repository: workflows that never hand secrets to a fork's pull request (no `pull_request_target`
   with a checkout of the fork; the release workflow's signing secrets only on tags), least `permissions:`, and the
   merge's full suite moved to CI (`merge_task --remote`: the light checks here, the tests and goldens on a pushed
   check branch, `oss` fast-forwarded on green).
5. For an outside reader: README and CONTRIBUTING (how to build, how to run the tests, where the rules live:
   AGENTS.md, `docs/map/`), LICENSE (GPL-3.0, present), a SECURITY note (how to report privately).
6. The flip: visibility public; `AGENTS.local.md`'s «no remote or cloud agents while the repository is private»
   revisited with the person; the private-card rule (`backlog/private/`) stays.

## Notes
Moved here from B-0647 on 2026-12-08: the history, secrets, branch and README items; B-0647 keeps the release.

## Audit, 2026-12-08 (step 1)
Run on this machine, read-only, over every branch: gitleaks 8.30.1 (checksum checked), `git log --all` pickaxe.
- Secrets: 22 findings in 3,666 commits, none live — the fixtures' base64 of «hello…» as WireGuard and mihomo keys,
  the design kits' sample passwords and a TEST-NET endpoint (203.0.113.24), a test TLS key for a local server, a
  redaction test's `key=`. The report is redacted and stays in the scratchpad.
- Never committed: any `backlog/private/` card, `AGENTS.local.md`, `.env*` (only `.env.release.example`, placeholders,
  since deleted), `key.properties`, `local.properties`, a keystore.
- Personal data, a decision for the person:
  - the author email: a personal Gmail on 3,747 of 3,753 commits (three under the GitHub noreply, two under another
    Gmail); only a history rewrite changes it;
  - real data in walk notes, allowed for test devices by `AGENTS.local.md` but public once the repository is: the
    AmneziaWG server's address (in `B-0642` and `B-0648` now, three commits in all), the home Wi-Fi's name (`B-0473`,
    two commits), a provider server's name (`B-0246`, two commits), the test phone's adb serial (50 commits; harmless);
  - the Figma file key of the old design file in the `icons-sync` and `tokens-sync` skills.
- Not found: subscription links or tokens in URLs in the cards, docs or skills; the provider's domains.
- Weight: 1.07 GiB packed (B-0647).
