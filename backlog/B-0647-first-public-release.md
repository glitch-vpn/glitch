# B-0647: The first public release: what the cut-over from oss to main needs

Domain: release, repo
Kind: decision
Weight: blocks a release
Found: 2026-12-03, the person asked whether a skill covers the release before going public
Related: B-0611, B-0684

## What happens

The `release` skill prepares an ordinary release (version, notes, checks, builds, tag). Nothing lists what
the first public release needs once, when `oss` becomes the public `main` (CLAUDE.md: «main stays untouched
until the cut-over»).

## What should happen

A checklist walked once before the cut-over, each item ticked here with its commit or link:

- History: edited, not squashed whole. The cards cite commits by hash in their Done, Evidence and walk notes,
  and `git blame` carries the why of a line. Rewrite only what must not go public (`git filter-repo` on the
  commits or paths that hold it), or collapse an early stretch up to a point the cards do not reach, and map
  the old hashes the cards cite to the new ones (the person, 2026-12-03).
- Secrets: a scan of the whole history, not only the tree (gitleaks or trufflehog), and of the sibling
  repositories that go public with it.
- Licences: every dependency's licence and NOTICE.md against what the build carries (`docs/map/release.md`).
- Google Play: the VpnService declaration in Play Console with the in-app disclosure's video (90 s or less,
  B-0611), the Data safety form, the store listing.
- The repository: README and CONTRIBUTING for an outside reader, `oss` to `main`, branch protection, signing
  keys and store credentials in GitHub Secrets only, the first tag through the `release` skill.
- Leftovers of the proprietary build (S3 uploads, DNS manifests, submodules) gone (`release` skill, *Rules*).

## Notes

A card rather than a skill: it happens once.


2026-12-08: the repository goes public before v1 (the person); the history, secrets, branches, README and CI items
moved to B-0684, which is walked first. This card keeps what the first release itself needs: licences, Google
Play, the proprietary leftovers and the first tag.
## Before the first release: the repository's weight (2026-12-05, the person)
Measured 5 Dec 2026: the packed repository is 1.07 GiB, of which 11,275 historical golden blobs are 411 MB; the
current goldens are 1,853 files, 76 MB. GitHub takes it (no file near 100 MB; it recommends under 1 GB), but a public
clone downloads about a gigabyte. Think it over when the history is edited:
- Editing the history keeps only the goldens that stand at the cut, which shrinks the pack several times.
- Lossless recompression of the PNGs (oxipng, typically 30–50 % smaller) only if Flutter's golden comparator compares
  decoded pixels rather than file bytes; check that first, or every golden fails.
- Not Git LFS: its free quota (1 GB storage, 1 GB transfer a month) runs out on a public repository's clones.
